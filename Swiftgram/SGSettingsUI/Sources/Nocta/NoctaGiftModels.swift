import Foundation

public struct NoctaGiftType: Identifiable, Hashable, Sendable {
    public let kind: String
    public let emoji: String
    public let name: String
    public let price: Int
    public let catalogID: Int64

    public var id: String { kind }
}

public struct NoctaBackdrop: Identifiable, Hashable, Sendable {
    public let key: String
    public let name: String
    public let centerHex: String
    public let edgeHex: String
    public let patternHex: String
    public let textHex: String
    public var id: String { key }
}

public struct NoctaPattern: Identifiable, Hashable, Sendable {
    public let key: String
    public let name: String
    public let glyph: String
    public var id: String { key }
}

public struct NoctaTrait: Identifiable, Hashable, Sendable {
    public let key: String
    public let name: String
    public var id: String { key }
}

public enum NoctaGiftCatalog {
    public static let all: [NoctaGiftType] = [
        NoctaGiftType(kind: "plush_pepe", emoji: "🐸", name: "Plush Pepe", price: 250, catalogID: 5_936_013_938_331_222_567),
        NoctaGiftType(kind: "durovs_cap", emoji: "🧢", name: "Durov's Cap", price: 300, catalogID: 5_915_521_180_483_191_380),
        NoctaGiftType(kind: "heart_locket", emoji: "💝", name: "Heart Locket", price: 400, catalogID: 5_868_455_043_362_980_631),
        NoctaGiftType(kind: "signet_ring", emoji: "💍", name: "Signet Ring", price: 500, catalogID: 5_936_085_638_515_261_992),
        NoctaGiftType(kind: "swiss_watch", emoji: "⌚", name: "Swiss Watch", price: 600, catalogID: 5_936_043_693_864_651_359),
        NoctaGiftType(kind: "toy_bear", emoji: "🧸", name: "Toy Bear", price: 700, catalogID: 5_868_220_813_026_526_561),
        NoctaGiftType(kind: "bunny_muffin", emoji: "🐰", name: "Bunny Muffin", price: 800, catalogID: 5_935_936_766_358_847_989),
        NoctaGiftType(kind: "nail_bracelet", emoji: "💅", name: "Nail Bracelet", price: 900, catalogID: 5_870_720_080_265_871_962),
        NoctaGiftType(kind: "diamond_ring", emoji: "💎", name: "Diamond Ring", price: 1_200, catalogID: 5_868_503_709_637_411_929),
        NoctaGiftType(kind: "crystal_ball", emoji: "🔮", name: "Crystal Ball", price: 1_400, catalogID: 5_841_336_413_697_606_412),
        NoctaGiftType(kind: "santa_hat", emoji: "🎅", name: "Santa Hat", price: 1_600, catalogID: 5_983_471_780_763_796_287),
        NoctaGiftType(kind: "electric_skull", emoji: "💀", name: "Electric Skull", price: 1_800, catalogID: 5_846_192_273_657_692_751),
        NoctaGiftType(kind: "skull_flower", emoji: "🌺", name: "Skull Flower", price: 2_000, catalogID: 5_839_038_009_193_792_264),
        NoctaGiftType(kind: "jack_in_the_box", emoji: "🃏", name: "Jack-in-the-Box", price: 2_200, catalogID: 6_005_659_564_635_063_386),
        NoctaGiftType(kind: "spiced_wine", emoji: "🍷", name: "Spiced Wine", price: 2_500, catalogID: 5_913_442_287_462_908_725),
        NoctaGiftType(kind: "desk_calendar", emoji: "📅", name: "Desk Calendar", price: 2_800, catalogID: 5_782_988_952_268_964_995),
        NoctaGiftType(kind: "jester_hat", emoji: "🎭", name: "Jester Hat", price: 3_000, catalogID: 5_933_590_374_185_435_592),
        NoctaGiftType(kind: "cupid_charm", emoji: "🏹", name: "Cupid Charm", price: 3_500, catalogID: 5_868_561_433_997_870_501),
        NoctaGiftType(kind: "kissed_frog", emoji: "🐸", name: "Kissed Frog", price: 4_000, catalogID: 5_845_776_576_658_015_084),
        NoctaGiftType(kind: "astral_shard", emoji: "🌌", name: "Astral Shard", price: 4_500, catalogID: 5_933_629_604_416_717_361),
        NoctaGiftType(kind: "hypno_lollipop", emoji: "🍭", name: "Hypno Lollipop", price: 5_000, catalogID: 5_825_895_989_088_617_224),
        NoctaGiftType(kind: "snow_globe", emoji: "❄️", name: "Snow Globe", price: 5_500, catalogID: 5_981_132_629_905_245_483),
        NoctaGiftType(kind: "witch_hat", emoji: "🧙", name: "Witch Hat", price: 6_000, catalogID: 5_821_384_757_304_362_229),
        NoctaGiftType(kind: "mad_pumpkins", emoji: "🎃", name: "Mad Pumpkin", price: 6_500, catalogID: 5_841_632_504_448_025_405),
        NoctaGiftType(kind: "perfume_bottle", emoji: "🧴", name: "Perfume Bottle", price: 7_000, catalogID: 5_913_517_067_138_499_193),
        NoctaGiftType(kind: "eternal_candle", emoji: "🕯️", name: "Eternal Candle", price: 7_500, catalogID: 5_821_205_665_758_053_411),
        NoctaGiftType(kind: "berries", emoji: "🍓", name: "Berry Box", price: 8_000, catalogID: 5_882_252_952_218_894_938),
        NoctaGiftType(kind: "ginger_cookie", emoji: "🍪", name: "Ginger Cookie", price: 8_500, catalogID: 5_983_484_377_902_875_708),
        NoctaGiftType(kind: "star_notepad", emoji: "📒", name: "Star Notepad", price: 9_000, catalogID: 5_936_017_773_737_018_241),
        NoctaGiftType(kind: "candy_cane", emoji: "🍬", name: "Candy Cane", price: 9_500, catalogID: 6_003_373_314_888_696_650)
    ]

    public static let backdrops: [NoctaBackdrop] = [
        NoctaBackdrop(key: "midnight", name: "Midnight", centerHex: "#1B2A4A", edgeHex: "#070B18", patternHex: "#8FB4FF", textHex: "#FFFFFF"),
        NoctaBackdrop(key: "ocean", name: "Ocean", centerHex: "#1E6F9F", edgeHex: "#06283D", patternHex: "#7FDBFF", textHex: "#FFFFFF"),
        NoctaBackdrop(key: "sunset", name: "Sunset", centerHex: "#E86A3A", edgeHex: "#5A1E3C", patternHex: "#FFC857", textHex: "#FFFFFF"),
        NoctaBackdrop(key: "candy", name: "Candy", centerHex: "#FF8FB8", edgeHex: "#7A2150", patternHex: "#FFFFFF", textHex: "#FFFFFF"),
        NoctaBackdrop(key: "forest", name: "Forest", centerHex: "#237A57", edgeHex: "#0B2E21", patternHex: "#8FE3B0", textHex: "#FFFFFF"),
        NoctaBackdrop(key: "royal", name: "Royal", centerHex: "#6A3FD1", edgeHex: "#231046", patternHex: "#FFD166", textHex: "#FFFFFF"),
        NoctaBackdrop(key: "snow", name: "Snow", centerHex: "#DDEBFF", edgeHex: "#7A9CC6", patternHex: "#FFFFFF", textHex: "#1B2A4A"),
        NoctaBackdrop(key: "ember", name: "Ember", centerHex: "#B33A1F", edgeHex: "#2B0C08", patternHex: "#FFB703", textHex: "#FFFFFF"),
        NoctaBackdrop(key: "lavender", name: "Lavender", centerHex: "#9B7EDE", edgeHex: "#3A2466", patternHex: "#E0C3FC", textHex: "#FFFFFF"),
        NoctaBackdrop(key: "gold", name: "Golden", centerHex: "#D4A017", edgeHex: "#5C3D00", patternHex: "#FFE08A", textHex: "#2B1D00")
    ]

    public static let patterns: [NoctaPattern] = [
        NoctaPattern(key: "plain", name: "Plain", glyph: ""),
        NoctaPattern(key: "stars", name: "Stars", glyph: "✦"),
        NoctaPattern(key: "hearts", name: "Hearts", glyph: "♥"),
        NoctaPattern(key: "ribbon", name: "Ribbon", glyph: "〰"),
        NoctaPattern(key: "confetti", name: "Confetti", glyph: "✧"),
        NoctaPattern(key: "holo", name: "Holo", glyph: "◇"),
        NoctaPattern(key: "dots", name: "Dots", glyph: "•"),
        NoctaPattern(key: "snow", name: "Snow", glyph: "❄")
    ]

    public static let models: [NoctaTrait] = [
        NoctaTrait(key: "classic", name: "Classic"),
        NoctaTrait(key: "rare", name: "Rare"),
        NoctaTrait(key: "epic", name: "Epic"),
        NoctaTrait(key: "legendary", name: "Legendary"),
        NoctaTrait(key: "golden", name: "Golden"),
        NoctaTrait(key: "crafted", name: "Crafted")
    ]

    public static let attributes: [NoctaTrait] = [
        NoctaTrait(key: "original", name: "Original"),
        NoctaTrait(key: "lucky", name: "Lucky"),
        NoctaTrait(key: "signed", name: "Signed"),
        NoctaTrait(key: "glow", name: "Glow"),
        NoctaTrait(key: "mythic", name: "Mythic")
    ]

    public static func type(for kind: String) -> NoctaGiftType? {
        all.first { $0.kind == kind }
    }

    public static func backdrop(_ key: String) -> NoctaBackdrop {
        backdrops.first { $0.key == key } ?? backdrops[0]
    }

    public static func pattern(_ key: String) -> NoctaPattern {
        patterns.first { $0.key == key } ?? patterns[0]
    }

    public static func model(_ key: String) -> NoctaTrait {
        models.first { $0.key == key } ?? models[0]
    }

    public static func attribute(_ key: String) -> NoctaTrait {
        attributes.first { $0.key == key } ?? attributes[0]
    }
}

public struct NoctaGiftRecord: Codable, Hashable, Identifiable, Sendable {
    public let kind: String
    public let backdrop: String
    public let pattern: String
    public let model: String
    public let attr: String
    public let sender: Int64
    public let timestamp: Int64
    public let fromName: String?
    public let fromUsername: String?

    public var id: String { key }
    public var key: String { "\(kind)|\(backdrop)|\(pattern)|\(model)|\(attr)|\(sender)|\(timestamp)" }
    public var type: NoctaGiftType? { NoctaGiftCatalog.type(for: kind) }

    public init(
        kind: String,
        backdrop: String = "midnight",
        pattern: String = "plain",
        model: String = "classic",
        attr: String = "original",
        sender: Int64,
        timestamp: Int64 = Int64(Date().timeIntervalSince1970 * 1000),
        fromName: String? = nil,
        fromUsername: String? = nil
    ) {
        self.kind = kind
        self.backdrop = backdrop
        self.pattern = pattern
        self.model = model
        self.attr = attr
        self.sender = sender
        self.timestamp = timestamp
        self.fromName = fromName
        self.fromUsername = fromUsername
    }

    enum CodingKeys: String, CodingKey {
        case kind, backdrop, pattern, model, attr
        case sender = "from"
        case timestamp = "ts"
        case fromName, fromUsername
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try c.decode(String.self, forKey: .kind)
        guard NoctaGiftCatalog.type(for: kind) != nil else {
            throw DecodingError.dataCorruptedError(forKey: .kind, in: c, debugDescription: "Unknown Nocta gift kind")
        }
        self.kind = kind
        self.backdrop = (try? c.decode(String.self, forKey: .backdrop)) ?? "midnight"
        self.pattern = (try? c.decode(String.self, forKey: .pattern)) ?? "plain"
        self.model = (try? c.decode(String.self, forKey: .model)) ?? "classic"
        self.attr = (try? c.decode(String.self, forKey: .attr)) ?? "original"
        self.sender = (try? c.decode(Int64.self, forKey: .sender)) ?? 0
        self.timestamp = (try? c.decode(Int64.self, forKey: .timestamp)) ?? 0
        self.fromName = try? c.decodeIfPresent(String.self, forKey: .fromName)
        self.fromUsername = try? c.decodeIfPresent(String.self, forKey: .fromUsername)
    }
}

public struct NoctaGiftFile: Codable, Sendable {
    public var updated: Int64
    public var premium: [Int64]
    public var owners: [String: [NoctaGiftRecord]]
    public var stars: [String: Int64]

    public init(updated: Int64 = 0, premium: [Int64] = [], owners: [String: [NoctaGiftRecord]] = [:], stars: [String: Int64] = [:]) {
        self.updated = updated
        self.premium = premium
        self.owners = owners
        self.stars = stars
    }

    enum CodingKeys: String, CodingKey { case updated, premium, owners, stars }

    private struct FailableGift: Decodable {
        let value: NoctaGiftRecord?
        init(from decoder: Decoder) throws {
            value = try? NoctaGiftRecord(from: decoder)
        }
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.updated = (try? c.decode(Int64.self, forKey: .updated)) ?? 0
        self.premium = (try? c.decode([Int64].self, forKey: .premium)) ?? []
        let rawOwners = (try? c.decode([String: [FailableGift]].self, forKey: .owners)) ?? [:]
        self.owners = rawOwners.mapValues { $0.compactMap(\.value) }
        self.stars = (try? c.decode([String: Int64].self, forKey: .stars)) ?? [:]
    }

    public func records(for userID: Int64) -> [NoctaGiftRecord] {
        owners[String(userID)] ?? []
    }
}

public struct NoctaPendingGift: Codable, Hashable, Identifiable, Sendable {
    public let to: Int64
    public let record: NoctaGiftRecord
    public var id: String { "\(to)|\(record.key)" }

    public init(to: Int64, record: NoctaGiftRecord) {
        self.to = to
        self.record = record
    }
}
