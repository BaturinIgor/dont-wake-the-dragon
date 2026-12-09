import Foundation

/// Idle workshops of the dragon's cave. Each one opens after a puzzle level.
public enum WorkshopID: String, Codable, CaseIterable, Sendable {
    case mine, smelter, forge, jewelry, treasury

    /// puzzle level that opens it
    public var unlockLevel: Int {
        switch self {
        case .mine: return 5
        case .smelter: return 12
        case .forge: return 32
        case .jewelry: return 62
        case .treasury: return 92
        }
    }

    /// gold per hour at level 1
    public var baseIncome: Double {
        switch self {
        case .mine: return 60
        case .smelter: return 150
        case .forge: return 420
        case .jewelry: return 1_100
        case .treasury: return 2_800
        }
    }

    /// first upgrade cost
    public var baseCost: Double { baseIncome * 2.5 }

    /// imp role that boosts it
    public var role: ImpRole {
        switch self {
        case .mine: return .miner
        case .smelter: return .oiler
        case .forge: return .smith
        case .jewelry: return .jeweler
        case .treasury: return .carrier
        }
    }
}

public enum ImpRole: String, Codable, CaseIterable, Sendable {
    case smith, miner, jeweler, oiler, carrier, foreman
}

/// A collectible imp: role + name. Chests drop them, duplicates level them up.
public struct ImpSpec: Codable, Hashable, Sendable {
    public let id: String
    public let role: ImpRole
    public let rarity: Int        // 0 common ... 3 legendary
}

/// Album cards: every item of the game is a card. Rarity grows with the item's tier.
public struct CardSpec: Codable, Hashable, Sendable {
    public let id: String         // item id (sprite name)
    public let album: String
    public let rarity: Int        // 0 common, 1 rare, 2 epic, 3 legendary, 4 mythic
}

public enum Catalog {
    public static let albums: [(id: String, rarity: Int, items: [String])] = [
        ("raw", 0, ["gold_nugget", "silver_ore", "iron_ore", "copper_ore", "coal", "ruby_raw", "sapphire_raw", "emerald_raw",
                    "amethyst_raw", "diamond_raw", "crystal_shard", "sulfur", "obsidian_shard", "dragon_scale", "bone", "mushroom"]),
        ("forged", 1, ["ingot_gold", "ingot_silver", "ingot_iron", "ingot_copper", "ingot_steel", "ruby", "sapphire", "emerald",
                       "amethyst", "diamond", "coin_gold", "coin_silver", "gold_wire", "nails", "molten_gold", "obsidian_polished"]),
        ("treasure", 2, ["crown", "tiara", "goblet", "ring", "necklace", "bracelet", "scepter", "sword", "shield", "helmet",
                         "chest_small", "cat_statue", "jeweled_egg", "key_gold", "pocket_watch", "music_box"]),
        ("legend", 3, ["egg_red", "egg_blue", "egg_gold", "rune_stone", "amulet", "wizard_ring", "cursed_crown", "phoenix_feather",
                       "star_crystal", "moon_pearl", "kings_seal", "magic_lamp", "crystal_skull", "ancient_coin", "golden_harp", "holy_grail"]),
        ("newyear", 2, ["gingerbread_coin", "candycane_ingot", "snowflake", "frozen_ruby", "ornament", "snow_globe", "gift_box",
                        "star_topper", "ice_crown", "frosted_goblet", "holly_wreath", "bell", "sled", "snowman_gold", "mittens", "egg_ice"]),
    ]

    public static let cards: [CardSpec] = albums.flatMap { a in
        a.items.enumerated().map { i, id in
            // the last 4 cards of every album are one rarity higher
            CardSpec(id: id, album: a.id, rarity: min(4, a.rarity + (i >= 12 ? 1 : 0)))
        }
    }

    public static let cardByID: [String: CardSpec] = Dictionary(uniqueKeysWithValues: cards.map { ($0.id, $0) })

    /// event albums are only in the drop pool while their event runs
    public static let eventAlbums: Set<String> = ["newyear"]

    public static let imps: [ImpSpec] = {
        var out: [ImpSpec] = []
        let names = ["grub", "soot", "fizz", "nib", "clank", "ember"]
        for (r, role) in ImpRole.allCases.enumerated() {
            for (k, n) in names.enumerated() where (k + r) % 2 == 0 {
                out.append(ImpSpec(id: "\(role.rawValue)_\(n)", role: role, rarity: min(3, k / 2)))
            }
        }
        return out
    }()

    /// rare card variants (art: Gemini edits of the item sheets)
    public enum Variant: String, Codable, CaseIterable, Sendable { case plain, golden, cursed, frozen }
}
