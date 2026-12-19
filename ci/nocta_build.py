#!/usr/bin/env python3
"""Build an unsigned Nocta-Telegram-iOS IPA on a macOS runner with Xcode 27."""
import argparse
import hashlib
import json
import os
import plistlib
import re
import shutil
import subprocess
import sys
import time
import zipfile
from pathlib import Path


def run(args, cwd=None, capture=False, env=None):
    print('+ ' + ' '.join(map(str, args)), flush=True)
    result = subprocess.run(list(map(str, args)), cwd=cwd, check=True, text=True,
                            stdout=subprocess.PIPE if capture else None, env=env)
    return result.stdout


_QUIET_DIAGNOSTIC = re.compile(r'^\S+:\d+:\d+: (warning|note|remark): ')
_PROGRESS = re.compile(r'^\[[\d,]+ / [\d,]+\] ')


def run_build(args, cwd=None):
    print('+ ' + ' '.join(map(str, args)), flush=True)
    process = subprocess.Popen(list(map(str, args)), cwd=cwd, text=True, errors='replace',
                               stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    quiet = False
    last_progress = None
    for line in process.stdout:
        if _QUIET_DIAGNOSTIC.match(line):
            quiet = True
            continue
        if quiet and (line[:1] in (' ', '\t', '|') or not line.strip()):
            continue
        quiet = False
        if _PROGRESS.match(line):
            now = time.monotonic()
            if last_progress is not None and now - last_progress < 60.0:
                continue
            last_progress = now
        print(line, end='', flush=True)
    if process.wait() != 0:
        subprocess.run(['df', '-h', str(cwd or '.')])
        raise subprocess.CalledProcessError(process.returncode, args)


def verify_ipa(path):
    with zipfile.ZipFile(path) as archive:
        corrupt = archive.testzip()
        if corrupt:
            raise ValueError('Corrupt IPA: ' + corrupt)
        mains = [n for n in archive.namelist() if re.fullmatch(r'Payload/[^/]+\.app/Info\.plist', n)]
        if len(mains) != 1:
            raise ValueError('IPA must contain exactly one main application')
        info = plistlib.loads(archive.read(mains[0]))
        if 'iPhoneOS' not in info.get('CFBundleSupportedPlatforms', []):
            raise ValueError('IPA is not a device build')
        executable = mains[0].rsplit('/', 1)[0] + '/' + info['CFBundleExecutable']
        if executable not in archive.namelist() or archive.getinfo(executable).file_size == 0:
            raise ValueError('Missing application executable')
        return {key: info.get(key) for key in
                ['CFBundleIdentifier', 'CFBundleShortVersionString', 'CFBundleVersion', 'CFBundleSupportedPlatforms']}


def build(source, output, env):
    if sys.platform != 'darwin':
        raise RuntimeError('The iOS build requires macOS')
    configuration = env.get('NOCTA_CONFIGURATION', 'release_arm64')
    if configuration not in ('release_arm64', 'debug_arm64'):
        raise ValueError('Unknown configuration: ' + configuration)
    versions = json.loads((source / 'versions.json').read_text(encoding='utf-8'))
    xcode = run(['xcodebuild', '-version'], capture=True).strip()
    if xcode.splitlines()[0] != 'Xcode ' + versions['xcode']:
        raise RuntimeError('Xcode does not match versions.json: ' + xcode.splitlines()[0])
    run(['git', 'rev-parse', 'HEAD'], cwd=source, capture=True)

    output.mkdir(parents=True, exist_ok=True)
    build_input = source / 'build-input'
    build_input.mkdir(exist_ok=True)
    config_path = build_input / 'nocta-ci-configuration.json'
    config = json.loads((source / 'build-system/appstore-configuration.json').read_text(encoding='utf-8'))
    # Unsigned/re-signed IPAs have no iCloud/CloudKit entitlement; CKContainer.default() traps with brk 1 at launch.
    config['enable_icloud'] = False
    config_path.write_text(json.dumps(config, indent=2) + '\n', encoding='utf-8')
    config_path.chmod(0o600)

    rc_path = source / '.bazelrc'
    original_rc = rc_path.read_bytes()
    rules_path = source / 'build-system/bazel-rules/rules_apple/apple/internal/ios_rules.bzl'
    original_rules = rules_path.read_bytes()

    run_number = int(env.get('GITHUB_RUN_NUMBER', '1'))
    run_attempt = int(env.get('GITHUB_RUN_ATTEMPT', '1'))
    number = 200000 + run_number * 100 + run_attempt
    manifest = {
        'name': 'Nocta-Telegram-iOS',
        'upstream': 'Swiftgram/Telegram-iOS',
        'configuration': configuration,
        'signing': 'unsigned / disable_legacy_signing; requires re-signing to install',
        'build_number': number,
        'xcode': xcode,
        'versions': versions,
        'status': 'running',
    }
    manifest_path = output / 'build-manifest.json'

    def save_manifest():
        manifest_path.write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')

    save_manifest()
    try:
        rules_text = original_rules.decode('utf-8')
        guard = ('    if platform_prerequisites.platform.is_device:\n'
                 '        processor_partials.append(\n'
                 '            partials.provisioning_profile_partial(')
        if guard in rules_text:
            rules_text = rules_text.replace(guard, guard.replace(
                'platform.is_device:',
                'platform.is_device and "disable_legacy_signing" not in features:'))
            rules_path.write_text(rules_text, encoding='utf-8')
        elif 'disable_legacy_signing' not in rules_text:
            raise RuntimeError('Unexpected rules_apple provisioning-profile guard')

        rc_path.write_bytes(original_rc + b'\n# Temporary Nocta unsigned CI settings\n'
                            b'build --action_env=PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin\n'
                            b'build --//Telegram:disableProvisioningProfiles=true\n'
                            b'build --features=disable_legacy_signing\n'
                            b'build --jobs=2\n'
                            b'build --worker_max_instances=SwiftCompile=1\n'
                            b'build --experimental_ui_max_stdouterr_bytes=-1\n'
                            b'build --@build_bazel_rules_swift//swift:copt=-no-warnings-as-errors\n')

        sys.path.insert(0, str(source / 'build-system/Make'))
        from BazelLocation import locate_bazel, calculate_sha256
        os.chdir(source)
        bazel = Path(locate_bazel(str(source), None, None))
        expected_version, expected_hash = versions['bazel'].split(':', 1)
        if calculate_sha256(str(bazel)) != expected_hash:
            raise RuntimeError('Downloaded Bazel does not match versions.json SHA256')
        bazel_version = run([str(bazel), '--version'], capture=True).strip()
        if bazel_version != 'bazel ' + expected_version:
            raise RuntimeError('Wrong Bazel version: ' + bazel_version)
        manifest['bazel'] = bazel_version
        manifest['bazel_sha256'] = expected_hash
        save_manifest()

        make = [sys.executable, '-u', 'build-system/Make/Make.py', '--bazel=' + str(bazel)]
        cache = env.get('NOCTA_BAZEL_CACHE')
        if cache:
            os.makedirs(cache, exist_ok=True)
            make.append('--cacheDir=' + cache)
        common = ['--configurationPath=' + str(config_path),
                  '--xcodeManagedCodesigning',
                  '--buildNumber=' + str(number)]

        run(make + ['generateProject'] + common + ['--disableProvisioningProfiles'], cwd=source)
        run_build(make + ['build'] + common + ['--configuration=' + configuration], cwd=source)

        ipa = None
        for candidate in ('bazel-bin/Telegram/Swiftgram.ipa', 'bazel-bin/Telegram/Telegram.ipa'):
            candidate_path = source / candidate
            if candidate_path.is_file():
                ipa = candidate_path
                break
        if ipa is None:
            matches = sorted(source.glob('bazel-out/applebin_ios-ios_arm*-opt-ST-*/bin/Telegram/*.ipa'))
            if matches:
                ipa = matches[0]
        if ipa is None:
            raise FileNotFoundError('Build finished but the IPA was not found')

        target = output / 'Nocta-Telegram-unsigned.ipa'
        shutil.copyfile(ipa, target)
        target.chmod(0o644)
        manifest['app'] = verify_ipa(target)
        manifest['ipa'] = target.name
        manifest['size_bytes'] = target.stat().st_size
        manifest['sha256'] = hashlib.sha256(target.read_bytes()).hexdigest()
        manifest['status'] = 'success'
        print('Verified device IPA: ' + str(target), flush=True)
    except BaseException as error:
        manifest['status'] = 'failed'
        manifest['failure_type'] = type(error).__name__
        raise
    finally:
        rules_path.write_bytes(original_rules)
        rc_path.write_bytes(original_rc)
        config_path.unlink(missing_ok=True)
        save_manifest()


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--source', type=Path, default=Path('.'))
    parser.add_argument('--output', type=Path, default=Path('artifacts'))
    args = parser.parse_args()
    build(args.source.resolve(), args.output.resolve(), os.environ)
