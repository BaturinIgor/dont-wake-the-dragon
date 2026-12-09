import Foundation

/// Every number of the meta in one place. The app overrides it from Remote Config (`economy_json`),
/// the economy bots in the tests play against the defaults.
public struct EconomyConfig: Codable, Sendable {
    // lives
    public var maxLives = 5
    public var lifeRegenMinutes = 30.0
    public var lifeRefillGems = 30

    // puzzle rewards
    public var levelGoldBase = 40.0
    public var levelGoldGrowth = 1.022          // per level
    public var starBonus = [0.0, 0.0, 0.25, 0.6] // by stars
    public var replayFactor = 0.2               // replaying a cleared level
    public var bossChestEvery = 10
    public var surpriseChestLevels = [15, 25, 35]

    // workshops (idle)
    public var offlineCapHours = 8.0
    public var vipOfflineCapHours = 12.0
    public var upgradeCostGrowth = 1.55
    public var incomeGrowth = 1.32
    public var maxWorkshopLevel = 40

    // dragon growth by lifetime hoard (gold ever earned)
    public var dragonStages: [Double] = [0, 10_000, 2_500_000, 400_000_000]

    // prestige: runes = floor(sqrt(hoard / runeDivisor)) minus runes already earned
    public var runeDivisor = 250_000.0
    public var runeIncomeBonus = 0.10           // +10% workshop income per rune
    public var prestigeMinHoard = 1_500_000.0

    // gems
    public var gemsPerBossChest = 5
    public var gemsDailyLogin = [3, 3, 5, 3, 5, 8, 25]
    public var boosterPrices: [String: Int] = ["extraBelt": 25, "sleepPotion": 40, "hint": 15, "speedHour": 60]

    // chests: [gold multiplier of current level reward, gems, cards, boosters]
    public var chestCards: [String: Int] = ["wood": 1, "silver": 2, "gold": 4]
    public var chestGems: [String: Int] = ["wood": 0, "silver": 3, "gold": 10]
    public var chestGoldLevels: [String: Double] = ["wood": 1, "silver": 2.5, "gold": 6]

    // albums
    public var duplicateSparkles = [1, 2, 5, 10, 25]   // by rarity 0...4
    public var sparklesPerCardPick = 60
    public var albumGoldReward = 4000.0
    public var albumGemReward = 25

    // daily
    public var adLadder = [1, 3, 5, 10, 25]
    public var dailyQuestGold = 300.0
    public var dailyQuestGems = 3

    // imps: bonus to the workshop of their role per imp level
    public var impBonusPerLevel = 0.06
    public var impDupesToLevel = [1, 2, 4, 8, 15, 30]

    public init() {}

    public static let standard = EconomyConfig()

    /// Remote Config override: unknown keys ignored, missing keys keep defaults
    public static func from(json: String?) -> EconomyConfig {
        guard let json = json, let data = json.data(using: .utf8),
              let patch = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              var base = try? JSONSerialization.jsonObject(with: JSONEncoder().encode(EconomyConfig.standard)) as? [String: Any]
        else { return .standard }
        for (k, v) in patch where base[k] != nil { base[k] = v }
        guard let merged = try? JSONSerialization.data(withJSONObject: base),
              let cfg = try? JSONDecoder().decode(EconomyConfig.self, from: merged) else { return .standard }
        return cfg
    }
}
