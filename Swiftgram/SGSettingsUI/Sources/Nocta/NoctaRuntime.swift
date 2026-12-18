import Combine
import Foundation
import SwiftUI

@MainActor
final class NoctaRuntime: ObservableObject {
    let account = NoctaAccountStore()
    let gifts = NoctaGiftStore()
    let badges = NoctaBadgeStore()
    let banners = NoctaBannerStore()

    private var sync: NoctaSyncService?
    private var periodic: Task<Void, Never>?
    private var started = false

    func start() {
        guard !started else { return }
        started = true
        applyAccount()

        sync = NoctaSyncService { [weak self] event in
            Task { @MainActor in
                await self?.handle(event)
            }
        }
        sync?.start()

        periodic = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(NoctaConfig.slowRefreshInterval * 1_000_000_000))
                if Task.isCancelled { return }
                await self.gifts.flushPending()
                await self.gifts.refresh(force: true)
                await self.badges.refresh(force: true)
            }
        }

        Task {
            await gifts.flushPending()
            await gifts.refresh(force: true)
            await badges.refresh(force: true)
        }
    }

    func applyAccount() {
        gifts.selfID = account.id
        gifts.selfName = account.name
        gifts.selfUsername = account.username
    }

    func applyProfile(_ profile: NoctaProfile) {
        if account.id != profile.userID {
            account.id = profile.userID
        }
        if account.name != profile.name {
            account.name = profile.name
        }
        if account.username != profile.username {
            account.username = profile.username
        }
        applyAccount()
    }

    private func handle(_ event: NoctaSyncEvent) async {
        switch event {
        case .gifts:
            await gifts.flushPending()
            await gifts.refresh(force: true)
        case .badges:
            await badges.refresh(force: true)
        case .banners:
            break
        case .all:
            await gifts.flushPending()
            await gifts.refresh(force: true)
            await badges.refresh(force: true)
        }
    }

    var diagnosticsText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0"
        return NoctaDiagnostics(
            appVersion: version,
            giftsUpdated: gifts.remote.updated,
            badgesUpdated: badges.remote.updated,
            pendingGifts: gifts.pendingCount(),
            lastError: gifts.lastError ?? badges.lastError
        ).exportText
    }
}
