import Foundation

public struct NoctaBadge: Codable, Hashable, Identifiable, Sendable {
    public let userID: Int64
    public var label: String
    public var backgroundHex: String
    public var foregroundHex: String
    public var id: Int64 { userID }

    public init(userID: Int64, label: String = "VIP", backgroundHex: String = "#F1C453", foregroundHex: String = "#2B1D00") {
        self.userID = userID
        self.label = label
        self.backgroundHex = backgroundHex
        self.foregroundHex = foregroundHex
    }

    enum CodingKeys: String, CodingKey {
        case userID = "id"
        case label
        case backgroundHex = "bg"
        case foregroundHex = "fg"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.userID = try c.decode(Int64.self, forKey: .userID)
        self.label = (try? c.decode(String.self, forKey: .label)) ?? "VIP"
        self.backgroundHex = (try? c.decode(String.self, forKey: .backgroundHex)) ?? "#F1C453"
        self.foregroundHex = (try? c.decode(String.self, forKey: .foregroundHex)) ?? "#2B1D00"
    }
}

public struct NoctaBadgeFile: Codable, Sendable {
    public var updated: Int64
    public var badges: [NoctaBadge]

    public init(updated: Int64 = 0, badges: [NoctaBadge] = []) {
        self.updated = updated
        self.badges = badges
    }

    enum CodingKeys: String, CodingKey { case updated, badges }

    private struct FailableBadge: Decodable {
        let value: NoctaBadge?
        init(from decoder: Decoder) throws {
            value = try? NoctaBadge(from: decoder)
        }
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.updated = (try? c.decode(Int64.self, forKey: .updated)) ?? 0
        let rawBadges = (try? c.decode([FailableBadge].self, forKey: .badges)) ?? []
        self.badges = rawBadges.compactMap(\.value)
    }
}

public enum NoctaBadgePresets {
    public static let all: [(background: String, foreground: String)] = [
        ("#F1C453", "#2B1D00"),
        ("#E0483F", "#FFFFFF"),
        ("#7A5CFF", "#FFFFFF"),
        ("#2E9BFF", "#FFFFFF"),
        ("#23C16B", "#08331E"),
        ("#FF7AB8", "#3A0A22"),
        ("#30343F", "#FFFFFF"),
        ("#FF8A3D", "#2A0E00")
    ]
}

public struct NoctaHexColor: Hashable, Sendable {
    public let red: Double
    public let green: Double
    public let blue: Double

    public init?(hex: String) {
        var clean = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if clean.hasPrefix("#") { clean.removeFirst() }
        guard clean.count == 6 || clean.count == 8, let value = UInt64(clean, radix: 16) else {
            return nil
        }
        let rgb = clean.count == 8 ? (value & 0xFFFFFF) : value
        self.red = Double((rgb >> 16) & 0xFF) / 255.0
        self.green = Double((rgb >> 8) & 0xFF) / 255.0
        self.blue = Double(rgb & 0xFF) / 255.0
    }

    public init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    public var hex: String {
        func channel(_ value: Double) -> Int {
            Int((min(max(value, 0), 1) * 255).rounded())
        }
        return String(format: "#%02X%02X%02X", channel(red), channel(green), channel(blue))
    }
}
