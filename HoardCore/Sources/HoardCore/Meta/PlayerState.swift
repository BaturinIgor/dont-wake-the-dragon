import Foundation

/// Everything the game remembers about the player. Codable: the app saves it as JSON (+ iCloud KVS, as in «Жуки»).
public struct PlayerState: Codable, Sendable, Equatable {
    public var version = 1

    // currencies
    public var gold: Double = 0
    public var gems = 20
    public var runes = 0            // unspent prestige runes = permanent income bonus
    public var runesEarned = 0      // all runes ever earned
    public var sparkles = 0         // from duplicate cards

    // puzzle
    public var unlocked = 1
    public var stars: [Int: Int] = [:]
    public var lives = 5
    public var livesStamp: Date?    // when the next regen countdown started
    public var boosters: [String: Int] = ["extraBelt": 2, "sleepPotion": 1, "hint": 3]
    public var levelsWon = 0
    public var levelsLost = 0

    // cave
    public var workshops: [String: Int] = [:]   // WorkshopID.rawValue -> level (absent = locked)
    public var lastCollect: Date?
    public var hoardTotal: Double = 0           // lifetime gold: grows the dragon
    public var speedUntil: Date?                // x2 workshops (gems)
    public var prestiges = 0

    // collections
    public var cards: [String: Int] = [:]       // card id -> copies
    public var variants: [String: [String]] = [:] // card id -> rare variants owned
    public var albumsDone: [String] = []
    public var imps: [String: Int] = [:]        // imp id -> copies (level from dupes)

    // daily
    public var day: Int = 0                     // day index of the last daily rollover
    public var loginStreak = 0
    public var loginClaimedDay = -1
    public var adsToday = 0
    public var ladderClaimed: [Int] = []
    public var questDay = -1
    public var quests: [Quest] = []

    // shop
    public var vipUntil: Date?
    public var purchases: [String: Int] = [:]

    public init() {}

    public func isVIP(_ now: Date) -> Bool { (vipUntil ?? .distantPast) > now }
    public var totalStars: Int { stars.values.reduce(0, +) }
}

public struct Quest: Codable, Sendable, Equatable, Identifiable {
    public enum Kind: String, Codable, Sendable, CaseIterable {
        case winLevels, threeStars, collectCave, upgradeWorkshop, openChest, watchAd
    }
    public var id: String { kind.rawValue }
    public var kind: Kind
    public var target: Int
    public var progress = 0
    public var claimed = false
    public var done: Bool { progress >= target }
}

/// What the player gets. Applied in one place so analytics can log every source.
public struct Reward: Codable, Sendable, Equatable {
    public var gold: Double = 0
    public var gems = 0
    public var cards: [String] = []
    public var variants: [String: String] = [:]   // card -> variant
    public var imps: [String] = []
    public var boosters: [String: Int] = [:]
    public var lives = 0
    public var sparkles = 0
    public var chest: String?                     // a chest to open (wood/silver/gold)

    public init(gold: Double = 0, gems: Int = 0) { self.gold = gold; self.gems = gems }

    public var isEmpty: Bool {
        gold == 0 && gems == 0 && cards.isEmpty && imps.isEmpty && boosters.isEmpty && lives == 0 && sparkles == 0 && chest == nil
    }

    public static func + (a: Reward, b: Reward) -> Reward {
        var r = a
        r.gold += b.gold
        r.gems += b.gems
        r.cards += b.cards
        r.variants.merge(b.variants) { x, _ in x }
        r.imps += b.imps
        r.boosters.merge(b.boosters, uniquingKeysWith: +)
        r.lives += b.lives
        r.sparkles += b.sparkles
        r.chest = a.chest ?? b.chest
        return r
    }
}
