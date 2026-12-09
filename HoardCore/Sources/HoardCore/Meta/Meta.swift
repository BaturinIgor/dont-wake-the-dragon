import Foundation

/// Small deterministic RNG (tests and economy bots need repeatable drops).
public struct SplitMix: RandomNumberGenerator, Sendable {
    private var s: UInt64
    public init(seed: UInt64) { s = seed }
    public mutating func next() -> UInt64 {
        s &+= 0x9E3779B97F4A7C15
        var z = s
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

/// The meta rules: rewards, lives, workshops, dragon growth, chests, albums, imps, daily systems, prestige.
/// Pure functions over PlayerState with an explicit clock, so the economy bots can play months in a second.
public struct Meta {
    public var cfg: EconomyConfig
    public var rng: SplitMix

    public init(config: EconomyConfig = .standard, seed: UInt64 = UInt64(Date().timeIntervalSince1970)) {
        cfg = config
        rng = SplitMix(seed: seed)
    }

    // MARK: - apply rewards

    public mutating func apply(_ r: Reward, to p: inout PlayerState) {
        p.gold += r.gold
        p.hoardTotal += r.gold
        p.gems += r.gems
        p.lives = min(cfg.maxLives + 5, p.lives + r.lives)   // gifts may go over the cap a little
        p.sparkles += r.sparkles
        for (k, v) in r.boosters { p.boosters[k, default: 0] += v }
        for c in r.cards { addCard(c, to: &p) }
        for (c, v) in r.variants where !(p.variants[c] ?? []).contains(v) { p.variants[c, default: []].append(v) }
        for i in r.imps { p.imps[i, default: 0] += 1 }
    }

    private mutating func addCard(_ id: String, to p: inout PlayerState) {
        let had = p.cards[id] ?? 0
        p.cards[id] = had + 1
        if had > 0, let spec = Catalog.cardByID[id] {
            p.sparkles += cfg.duplicateSparkles[min(spec.rarity, cfg.duplicateSparkles.count - 1)]
        }
    }

    // MARK: - lives

    public func lives(_ p: PlayerState, now: Date) -> (count: Int, nextIn: TimeInterval?) {
        guard p.lives < cfg.maxLives, let stamp = p.livesStamp else { return (p.lives, nil) }
        let period = cfg.lifeRegenMinutes * 60
        let gained = Int(now.timeIntervalSince(stamp) / period)
        let count = min(cfg.maxLives, p.lives + gained)
        if count >= cfg.maxLives { return (count, nil) }
        let next = period - now.timeIntervalSince(stamp).truncatingRemainder(dividingBy: period)
        return (count, next)
    }

    public func refreshLives(_ p: inout PlayerState, now: Date) {
        guard let stamp = p.livesStamp, p.lives < cfg.maxLives else { p.livesStamp = nil; return }
        let period = cfg.lifeRegenMinutes * 60
        let gained = Int(now.timeIntervalSince(stamp) / period)
        if gained > 0 {
            p.lives = min(cfg.maxLives, p.lives + gained)
            p.livesStamp = p.lives >= cfg.maxLives ? nil : stamp.addingTimeInterval(Double(gained) * period)
        }
    }

    public func canPlay(_ p: PlayerState, level: Int, now: Date) -> Bool {
        level <= 10 || lives(p, now: now).count > 0
    }

    // MARK: - puzzle results

    public func levelGold(_ n: Int) -> Double {
        (cfg.levelGoldBase * pow(cfg.levelGoldGrowth, Double(n - 1))).rounded()
    }

    /// rewards for winning level `n` with `stars`. First clear pays full, replays pay a fraction.
    public mutating func win(level n: Int, stars: Int, items: [String], p: inout PlayerState, now: Date) -> Reward {
        let first = (p.stars[n] ?? 0) == 0
        let newStars = max(0, stars - (p.stars[n] ?? 0))
        var r = Reward()
        let base = levelGold(n) * (1 + cfg.starBonus[min(3, stars)])
        r.gold = (first ? base : base * cfg.replayFactor).rounded()
        if first {
            // the items the level made go to the album (the first time only)
            for i in Set(items) where Catalog.cardByID[i] != nil && (p.cards[i] ?? 0) == 0 { r.cards.append(i) }
            if n % cfg.bossChestEvery == 0 {
                r.chest = n % 50 == 0 ? "gold" : "silver"
                r.gems += cfg.gemsPerBossChest
            } else if cfg.surpriseChestLevels.contains(n) || (n > 40 && n % 15 == 0) {
                r.chest = "wood"
            }
        }
        r.gems += newStars == 3 && first ? 1 : 0
        p.stars[n] = max(p.stars[n] ?? 0, stars)
        if n >= p.unlocked { p.unlocked = n + 1 }
        p.levelsWon += 1
        progressQuest(.winLevels, 1, &p)
        if stars == 3 { progressQuest(.threeStars, 1, &p) }
        // workshops open with the levels
        for w in WorkshopID.allCases where n >= w.unlockLevel && p.workshops[w.rawValue] == nil {
            p.workshops[w.rawValue] = 1
            if p.lastCollect == nil { p.lastCollect = now }
        }
        apply(r, to: &p)
        return r
    }

    /// the dragon woke: a life is spent (the first 10 levels are free)
    public func lose(level n: Int, p: inout PlayerState, now: Date) {
        p.levelsLost += 1
        guard n > 10 else { return }
        refreshLives(&p, now: now)
        if p.lives >= cfg.maxLives { p.livesStamp = now }
        p.lives = max(0, p.lives - 1)
    }

    // MARK: - boosters & gems

    public func price(_ booster: String) -> Int { cfg.boosterPrices[booster] ?? 999 }

    /// spend one booster, buying it with gems if there is none
    public func useBooster(_ id: String, p: inout PlayerState) -> Bool {
        if (p.boosters[id] ?? 0) > 0 { p.boosters[id]! -= 1; return true }
        let cost = price(id)
        guard p.gems >= cost else { return false }
        p.gems -= cost
        return true
    }

    public func refillLives(p: inout PlayerState) -> Bool {
        guard p.gems >= cfg.lifeRefillGems, p.lives < cfg.maxLives else { return false }
        p.gems -= cfg.lifeRefillGems
        p.lives = cfg.maxLives
        p.livesStamp = nil
        return true
    }

    // MARK: - workshops

    public func impBonus(_ w: WorkshopID, _ p: PlayerState) -> Double {
        var levels = 0
        for (id, copies) in p.imps {
            guard let spec = Catalog.imps.first(where: { $0.id == id }), spec.role == w.role else { continue }
            levels += impLevel(copies: copies) + spec.rarity
        }
        return Double(levels) * cfg.impBonusPerLevel
    }

    public func impLevel(copies: Int) -> Int {
        var lvl = 1
        var need = 0
        for step in cfg.impDupesToLevel {
            need += step
            if copies > need { lvl += 1 } else { break }
        }
        return lvl
    }

    /// gold per hour of one workshop
    public func income(_ w: WorkshopID, _ p: PlayerState, now: Date) -> Double {
        guard let lvl = p.workshops[w.rawValue] else { return 0 }
        var v = w.baseIncome * pow(cfg.incomeGrowth, Double(lvl - 1))
        v *= 1 + impBonus(w, p)
        v *= 1 + Double(p.runes) * cfg.runeIncomeBonus
        if (p.speedUntil ?? .distantPast) > now { v *= 2 }
        return v
    }

    public func totalIncome(_ p: PlayerState, now: Date) -> Double {
        WorkshopID.allCases.reduce(0) { $0 + income($1, p, now: now) }
    }

    public func upgradeCost(_ w: WorkshopID, _ p: PlayerState) -> Double? {
        guard let lvl = p.workshops[w.rawValue], lvl < cfg.maxWorkshopLevel else { return nil }
        return (w.baseCost * pow(cfg.upgradeCostGrowth, Double(lvl - 1))).rounded()
    }

    public func upgrade(_ w: WorkshopID, p: inout PlayerState) -> Bool {
        guard let cost = upgradeCost(w, p), p.gold >= cost else { return false }
        p.gold -= cost
        p.workshops[w.rawValue]! += 1
        progressQuest(.upgradeWorkshop, 1, &p)
        return true
    }

    /// gold waiting in the workshops (capped at 8 h, VIP 12 h)
    public func pending(_ p: PlayerState, now: Date) -> Double {
        guard let last = p.lastCollect else { return 0 }
        let cap = (p.isVIP(now) ? cfg.vipOfflineCapHours : cfg.offlineCapHours) * 3600
        let secs = min(cap, max(0, now.timeIntervalSince(last)))
        return (totalIncome(p, now: now) * secs / 3600).rounded(.down)
    }

    /// collect; `doubled` after a rewarded video (the "копилка" in the concept)
    @discardableResult
    public mutating func collect(p: inout PlayerState, now: Date, doubled: Bool = false) -> Reward {
        let g = pending(p, now: now) * (doubled ? 2 : 1)
        p.lastCollect = now
        guard g > 0 else { return Reward() }
        progressQuest(.collectCave, 1, &p)
        let r = Reward(gold: g)
        apply(r, to: &p)
        return r
    }

    public func buySpeed(p: inout PlayerState, now: Date, hours: Double = 1) -> Bool {
        let cost = price("speedHour") * Int(hours.rounded(.up))
        guard p.gems >= cost else { return false }
        p.gems -= cost
        p.speedUntil = max(p.speedUntil ?? now, now).addingTimeInterval(hours * 3600)
        return true
    }

    // MARK: - dragon

    /// 1 baby, 2 young, 3 adult, 4 ancient
    public func dragonStage(_ p: PlayerState) -> Int {
        var s = 1
        for (i, t) in cfg.dragonStages.enumerated() where p.hoardTotal >= t { s = i + 1 }
        return s
    }

    // MARK: - chests

    public mutating func openChest(_ kind: String, p: inout PlayerState, includeEvent: Bool = false) -> Reward {
        var r = Reward()
        r.gold = (levelGold(max(1, p.unlocked)) * (cfg.chestGoldLevels[kind] ?? 1)).rounded()
        r.gems = cfg.chestGems[kind] ?? 0
        let n = cfg.chestCards[kind] ?? 1
        for _ in 0..<n {
            let card = randomCard(maxRarity: kind == "gold" ? 4 : kind == "silver" ? 3 : 2, includeEvent: includeEvent)
            r.cards.append(card)
            // rare variants: 3% silver, 10% gold chest
            let chance = kind == "gold" ? 0.10 : kind == "silver" ? 0.03 : 0.0
            if Double.random(in: 0..<1, using: &rng) < chance {
                let v = [Catalog.Variant.golden, .cursed, .frozen].randomElement(using: &rng)!
                r.variants[card] = v.rawValue
            }
        }
        if kind != "wood" || Double.random(in: 0..<1, using: &rng) < 0.3 {
            r.imps.append(Catalog.imps.randomElement(using: &rng)!.id)
        }
        if kind == "gold" { r.boosters["sleepPotion"] = 1 }
        progressQuest(.openChest, 1, &p)
        apply(r, to: &p)
        return r
    }

    private mutating func randomCard(maxRarity: Int, includeEvent: Bool) -> String {
        // lower rarities are much more common
        let weights = [60.0, 25.0, 10.0, 4.0, 1.0]
        let pool = Catalog.cards.filter { $0.rarity <= maxRarity && (includeEvent || !Catalog.eventAlbums.contains($0.album)) }
        let total = pool.reduce(0) { $0 + weights[$1.rarity] }
        var x = Double.random(in: 0..<total, using: &rng)
        for c in pool {
            x -= weights[c.rarity]
            if x < 0 { return c.id }
        }
        return pool.last!.id
    }

    /// sparkles buy a missing card of the player's choice
    public func pickCard(_ id: String, p: inout PlayerState) -> Bool {
        guard p.sparkles >= cfg.sparklesPerCardPick, (p.cards[id] ?? 0) == 0, Catalog.cardByID[id] != nil else { return false }
        p.sparkles -= cfg.sparklesPerCardPick
        p.cards[id] = 1
        return true
    }

    /// albums with every card collected and not yet rewarded
    public mutating func claimAlbums(p: inout PlayerState) -> Reward {
        var r = Reward()
        for a in Catalog.albums where !p.albumsDone.contains(a.id) && a.items.allSatisfy({ (p.cards[$0] ?? 0) > 0 }) {
            p.albumsDone.append(a.id)
            r = r + Reward(gold: cfg.albumGoldReward * Double(1 + a.rarity), gems: cfg.albumGemReward)
        }
        apply(r, to: &p)
        return r
    }

    public func albumProgress(_ album: String, _ p: PlayerState) -> (have: Int, total: Int) {
        guard let a = Catalog.albums.first(where: { $0.id == album }) else { return (0, 0) }
        return (a.items.filter { (p.cards[$0] ?? 0) > 0 }.count, a.items.count)
    }

    // MARK: - daily

    public static func dayIndex(_ date: Date, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: date)
        return Int((start.timeIntervalSince1970 / 86_400).rounded())
    }

    /// call on every launch/foreground
    public mutating func rollover(p: inout PlayerState, now: Date) {
        let d = Meta.dayIndex(now)
        guard d != p.day else { return }
        p.loginStreak = (d == p.day + 1) ? p.loginStreak + 1 : 1
        p.day = d
        p.adsToday = 0
        p.ladderClaimed = []
        p.questDay = d
        p.quests = makeQuests(p)
    }

    public func loginRewardAvailable(_ p: PlayerState) -> Bool { p.loginClaimedDay != p.day }

    public mutating func claimLogin(p: inout PlayerState) -> Reward? {
        guard loginRewardAvailable(p) else { return nil }
        p.loginClaimedDay = p.day
        let i = (max(1, p.loginStreak) - 1) % cfg.gemsDailyLogin.count
        var r = Reward(gold: levelGold(p.unlocked) * 2, gems: cfg.gemsDailyLogin[i])
        if i == cfg.gemsDailyLogin.count - 1 { r.chest = "silver" }
        apply(r, to: &p)
        return r
    }

    private mutating func makeQuests(_ p: PlayerState) -> [Quest] {
        var kinds = Quest.Kind.allCases.filter { k in
            k != .upgradeWorkshop && k != .collectCave || !p.workshops.isEmpty
        }
        kinds.shuffle(using: &rng)
        return kinds.prefix(3).map { k in
            switch k {
            case .winLevels: return Quest(kind: k, target: 5)
            case .threeStars: return Quest(kind: k, target: 3)
            case .collectCave: return Quest(kind: k, target: 2)
            case .upgradeWorkshop: return Quest(kind: k, target: 3)
            case .openChest: return Quest(kind: k, target: 1)
            case .watchAd: return Quest(kind: k, target: 2)
            }
        }
    }

    func progressQuest(_ k: Quest.Kind, _ n: Int, _ p: inout PlayerState) {
        for i in p.quests.indices where p.quests[i].kind == k && !p.quests[i].claimed {
            p.quests[i].progress = min(p.quests[i].target, p.quests[i].progress + n)
        }
    }

    public mutating func claimQuest(_ k: Quest.Kind, p: inout PlayerState) -> Reward? {
        guard let i = p.quests.firstIndex(where: { $0.kind == k }), p.quests[i].done, !p.quests[i].claimed else { return nil }
        p.quests[i].claimed = true
        var r = Reward(gold: cfg.dailyQuestGold * (1 + Double(p.unlocked) / 50), gems: cfg.dailyQuestGems)
        if p.quests.allSatisfy(\.claimed) { r.chest = "wood" }
        apply(r, to: &p)
        return r
    }

    /// a rewarded video was watched; returns ladder steps reached now
    public mutating func adWatched(p: inout PlayerState) {
        p.adsToday += 1
        progressQuest(.watchAd, 1, &p)
    }

    public func ladderReward(step: Int) -> Reward {
        switch step {
        case 1: var r = Reward(gold: 200); r.boosters["hint"] = 1; return r
        case 3: return Reward(gold: 600, gems: 2)
        case 5: var r = Reward(gems: 5); r.chest = "wood"; return r
        case 10: var r = Reward(gems: 10); r.chest = "silver"; return r
        default: var r = Reward(gems: 20); r.chest = "gold"; r.imps = [Catalog.imps.last!.id]; return r
        }
    }

    public mutating func claimLadder(step: Int, p: inout PlayerState) -> Reward? {
        guard cfg.adLadder.contains(step), p.adsToday >= step, !p.ladderClaimed.contains(step) else { return nil }
        p.ladderClaimed.append(step)
        let r = ladderReward(step: step)
        apply(r, to: &p)
        return r
    }

    // MARK: - prestige ("Великая переплавка")

    public func runesOnPrestige(_ p: PlayerState) -> Int {
        guard p.hoardTotal >= cfg.prestigeMinHoard else { return 0 }
        return max(0, Int((p.hoardTotal / cfg.runeDivisor).squareRoot()) - p.runesEarned)
    }

    /// melts the cave: workshops back to level 1 and gold to 0, runes are kept forever. Puzzle levels stay.
    public func prestige(p: inout PlayerState, now: Date) -> Int {
        let r = runesOnPrestige(p)
        guard r > 0 else { return 0 }
        p.runes += r
        p.runesEarned += r
        p.prestiges += 1
        p.gold = 0
        for k in p.workshops.keys { p.workshops[k] = 1 }
        p.lastCollect = now
        return r
    }
}
