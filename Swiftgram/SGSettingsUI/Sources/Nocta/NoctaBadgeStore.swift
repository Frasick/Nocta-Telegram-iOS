import Combine
import Foundation

@MainActor
public final class NoctaBadgeStore: ObservableObject {
    @Published public private(set) var remote = NoctaBadgeFile()
    @Published public private(set) var local: [NoctaBadge] = []
    @Published public private(set) var removed: Set<Int64> = []
    @Published public private(set) var isPublishing = false
    @Published public private(set) var lastError: String?

    private let defaults: UserDefaults
    private let relay: NoctaRelay
    private let remoteKey = "nocta.ios.badges.remote"
    private let localKey = "nocta.ios.badges.local"
    private let removedKey = "nocta.ios.badges.removed"

    public init(defaults: UserDefaults = .standard, relay: NoctaRelay = NoctaRelay()) {
        self.defaults = defaults
        self.relay = relay
        load()
    }

    public var all: [NoctaBadge] {
        var map: [Int64: NoctaBadge] = [:]
        for badge in remote.badges { map[badge.userID] = badge }
        for id in removed { map.removeValue(forKey: id) }
        for badge in local { map[badge.userID] = badge }
        return map.values.sorted { first, second in
            if first.label.localizedCaseInsensitiveCompare(second.label) == .orderedSame {
                return first.userID < second.userID
            }
            return first.label.localizedCaseInsensitiveCompare(second.label) == .orderedAscending
        }
    }

    public func badge(for userID: Int64) -> NoctaBadge? {
        if let badge = all.first(where: { $0.userID == userID }) { return badge }
        if userID == NoctaConfig.adminID {
            return NoctaBadge(userID: userID, label: "CREATOR", backgroundHex: "#E0483F", foregroundHex: "#FFFFFF")
        }
        return nil
    }

    public func save(_ badge: NoctaBadge) {
        guard badge.userID > 0 else { return }
        local.removeAll { $0.userID == badge.userID }
        local.append(badge)
        removed.remove(badge.userID)
        persist()
    }

    public func remove(userID: Int64) {
        local.removeAll { $0.userID == userID }
        if userID != NoctaConfig.adminID {
            removed.insert(userID)
        }
        persist()
    }

    public func refresh(force: Bool = false) async {
        let snapshot = await NoctaRemote.fetchBest(
            NoctaBadgeFile.self,
            mirrors: NoctaConfig.badgeMirrors,
            updated: { $0.updated }
        )
        guard let snapshot else {
            lastError = "Все зеркала бейджей недоступны"
            return
        }
        if snapshot.updated >= remote.updated {
            remote = snapshot.value
            persist()
        }
        lastError = nil
    }

    public func publish(token: String) async -> String? {
        let clean = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return "Нет GitHub-токена" }
        guard !isPublishing else { return "Публикация уже идёт" }
        isPublishing = true
        defer { isPublishing = false }

        let client = NoctaGitHubClient(token: clean)
        for attempt in 0..<3 {
            do {
                let (file, data) = try await client.getFile(path: NoctaConfig.badgesFile)
                let existing = (try? JSONDecoder().decode(NoctaBadgeFile.self, from: data)) ?? NoctaBadgeFile()
                var map: [Int64: NoctaBadge] = [:]
                for badge in existing.badges { map[badge.userID] = badge }
                for id in removed { map.removeValue(forKey: id) }
                for badge in local { map[badge.userID] = badge }
                let merged = NoctaBadgeFile(
                    updated: Int64(Date().timeIntervalSince1970 * 1000),
                    badges: map.values.sorted { $0.userID < $1.userID }
                )
                let output = try JSONEncoder().encode(merged)
                try await client.putFile(
                    path: NoctaConfig.badgesFile,
                    data: output,
                    message: "nocta: badges",
                    sha: file.sha
                )
                remote = merged
                removed.removeAll()
                persist()
                await client.purge(path: NoctaConfig.badgesFile)
                try? await relay.pingUpdated(scope: "badges")
                lastError = nil
                return nil
            } catch let error as NoctaGitHubError {
                if case .http(409) = error, attempt < 2 { continue }
                lastError = error.localizedDescription
                return error.localizedDescription
            } catch {
                lastError = error.localizedDescription
                return error.localizedDescription
            }
        }
        lastError = "Не удалось опубликовать бейджи"
        return lastError
    }

    private func load() {
        if let data = defaults.data(forKey: remoteKey),
           let decoded = try? JSONDecoder().decode(NoctaBadgeFile.self, from: data) {
            remote = decoded
        }
        if let data = defaults.data(forKey: localKey),
           let decoded = try? JSONDecoder().decode([NoctaBadge].self, from: data) {
            local = decoded
        }
        if let data = defaults.data(forKey: removedKey),
           let decoded = try? JSONDecoder().decode([Int64].self, from: data) {
            removed = Set(decoded)
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(remote) { defaults.set(data, forKey: remoteKey) }
        if let data = try? JSONEncoder().encode(local) { defaults.set(data, forKey: localKey) }
        if let data = try? JSONEncoder().encode(Array(removed)) { defaults.set(data, forKey: removedKey) }
    }
}
