import Combine
import Foundation

@MainActor
public final class NoctaGiftStore: ObservableObject {
    @Published public private(set) var remote = NoctaGiftFile()
    @Published public private(set) var pending: [NoctaPendingGift] = []
    @Published public private(set) var isRefreshing = false
    @Published public private(set) var lastError: String?
    @Published public private(set) var lastUpdated: Date?

    public var selfID: Int64 = 0
    public var selfName: String = ""
    public var selfUsername: String = ""

    private let defaults: UserDefaults
    private let relay: NoctaRelay
    private var lastRefreshAt: Date?
    private let remoteKey = "nocta.ios.gifts.remote"
    private let pendingKey = "nocta.ios.gifts.pending"
    private let refreshKey = "nocta.ios.gifts.lastRefresh"

    public init(defaults: UserDefaults = .standard, relay: NoctaRelay = NoctaRelay()) {
        self.defaults = defaults
        self.relay = relay
        load()
    }

    public func records(for userID: Int64) -> [NoctaGiftRecord] {
        guard userID > 0 else { return [] }
        return remote.records(for: userID)
    }

    public func pendingCount() -> Int {
        pending.count
    }

    public func refresh(force: Bool = false) async {
        if isRefreshing { return }
        if !force, let lastRefreshAt, Date().timeIntervalSince(lastRefreshAt) < NoctaConfig.refreshInterval {
            return
        }
        isRefreshing = true
        defer { isRefreshing = false }

        let snapshot = await NoctaRemote.fetchBest(
            NoctaGiftFile.self,
            mirrors: NoctaConfig.giftMirrors,
            updated: { $0.updated }
        )
        guard let snapshot else {
            lastError = "Все зеркала недоступны"
            return
        }
        if snapshot.updated >= remote.updated {
            remote = snapshot.value
            lastUpdated = Date()
            lastRefreshAt = Date()
            persistRemote()
        }
        prunePending()
        lastError = nil
    }

    @discardableResult
    public func send(_ record: NoctaGiftRecord, to: Int64) async -> String? {
        guard selfID > 0 else { return "Укажи Telegram ID в настройках" }
        guard to > 0 else { return "Укажи ID получателя" }
        guard record.type != nil else { return "Неизвестный подарок" }

        let now = Int64(Date().timeIntervalSince1970 * 1000)
        let outgoing = NoctaGiftRecord(
            kind: record.kind,
            backdrop: record.backdrop,
            pattern: record.pattern,
            model: record.model,
            attr: record.attr,
            sender: selfID,
            timestamp: now,
            fromName: selfName.isEmpty ? nil : selfName,
            fromUsername: selfUsername.isEmpty ? nil : selfUsername
        )

        let key = String(to)
        var list = remote.owners[key] ?? []
        list.removeAll { $0.key == outgoing.key }
        list.append(outgoing)
        if list.count > NoctaConfig.maxGiftsPerUser {
            list.removeFirst(list.count - NoctaConfig.maxGiftsPerUser)
        }
        remote.owners[key] = list
        remote.updated = now
        persistRemote()

        let item = NoctaPendingGift(to: to, record: outgoing)
        if !pending.contains(item) {
            pending.append(item)
            persistPending()
        }

        do {
            try await relay.sendGift(from: selfID, to: to, gift: outgoing)
            lastError = nil
            return nil
        } catch {
            lastError = error.localizedDescription
            return error.localizedDescription
        }
    }

    public func flushPending() async {
        guard !pending.isEmpty else { return }
        for item in pending {
            do {
                try await relay.sendGift(from: item.record.sender, to: item.to, gift: item.record)
            } catch {
                lastError = error.localizedDescription
            }
        }
    }

    private func prunePending() {
        let before = pending.count
        pending.removeAll { item in
            remote.records(for: item.to).contains { $0.key == item.record.key }
        }
        if pending.count != before {
            persistPending()
        }
    }

    private func load() {
        if let data = defaults.data(forKey: remoteKey),
           let decoded = try? JSONDecoder().decode(NoctaGiftFile.self, from: data) {
            remote = decoded
        }
        if let data = defaults.data(forKey: pendingKey),
           let decoded = try? JSONDecoder().decode([NoctaPendingGift].self, from: data) {
            pending = decoded
        }
        lastRefreshAt = defaults.object(forKey: refreshKey) as? Date
    }

    private func persistRemote() {
        if let data = try? JSONEncoder().encode(remote) {
            defaults.set(data, forKey: remoteKey)
        }
        defaults.set(Date(), forKey: refreshKey)
    }

    private func persistPending() {
        if let data = try? JSONEncoder().encode(pending) {
            defaults.set(data, forKey: pendingKey)
        }
    }
}
