import Foundation

public struct NoctaDiagnostics: Sendable {
    public let appVersion: String
    public let giftsUpdated: Int64
    public let badgesUpdated: Int64
    public let pendingGifts: Int
    public let lastError: String?

    public init(
        appVersion: String,
        giftsUpdated: Int64,
        badgesUpdated: Int64,
        pendingGifts: Int,
        lastError: String?
    ) {
        self.appVersion = appVersion
        self.giftsUpdated = giftsUpdated
        self.badgesUpdated = badgesUpdated
        self.pendingGifts = pendingGifts
        self.lastError = lastError
    }

    public var exportText: String {
        var lines = [
            "Nocta iOS \(appVersion)",
            "gifts.updated=\(giftsUpdated)",
            "badges.updated=\(badgesUpdated)",
            "pending.gifts=\(pendingGifts)"
        ]
        if let lastError, !lastError.isEmpty {
            lines.append("error=\(lastError)")
        }
        return lines.joined(separator: "\n")
    }
}
