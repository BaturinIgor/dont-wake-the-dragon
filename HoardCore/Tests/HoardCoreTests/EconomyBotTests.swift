import XCTest
@testable import HoardCore

/// Economy bots (Igor's rule from «Жуки»): bots play the meta for 60 days and we check that rewards
/// are not too generous, every resource has somewhere to go, and the dragon grows at a sane pace.
final class EconomyBotTests: XCTestCase {
    struct Profile {
        let name: String
        let sessionsPerDay: Int
        let levelsPerSession: Int
        let winRate: Double
        let adsPerDay: Int
    }

    struct DayLog {
        var day = 0, level = 0, stage = 1, gold = 0.0, gems = 0, income = 0.0, cards = 0, goldEarned = 0.0, goldSpent = 0.0, gemsSpent = 0
    }

    func play(_ prof: Profile, days: Int = 60, seed: UInt64 = 7) -> [DayLog] {
        var meta = Meta(seed: seed)
        var rng = SplitMix(seed: seed &+ 1)
        var p = PlayerState()
        var now = Date(timeIntervalSince1970: 1_800_000_000)
        var logs: [DayLog] = []
        var earned = 0.0, spent = 0.0, gemsSpent = 0
        for day in 1...days {
            meta.rollover(p: &p, now: now)
            if let r = meta.claimLogin(p: &p) { earned += r.gold; if let c = r.chest { earned += meta.openChest(c, p: &p).gold } }
            for s in 0..<prof.sessionsPerDay {
                let t = now.addingTimeInterval(Double(s) * 86_400 / Double(prof.sessionsPerDay) + 8 * 3600)
                earned += meta.collect(p: &p, now: t, doubled: s == 0 && prof.adsPerDay > 0).gold
                meta.refreshLives(&p, now: t)
                for _ in 0..<prof.levelsPerSession {
                    let n = p.unlocked
                    guard n <= LevelPack.count else { break }
                    guard meta.canPlay(p, level: n, now: t) else {
                        // a payer refills, others wait for the next session
                        if p.gems >= meta.cfg.lifeRefillGems && prof.winRate > 0.9 { _ = meta.refillLives(p: &p); gemsSpent += meta.cfg.lifeRefillGems } else { break }
                        continue
                    }
                    if Double.random(in: 0..<1, using: &rng) < prof.winRate {
                        let stars = [1, 2, 3, 3, 2, 3].randomElement(using: &rng)!
                        let items = LevelPack.level(n)!.orders.keys.map { $0 }
                        let r = meta.win(level: n, stars: stars, items: items, p: &p, now: t)
                        earned += r.gold
                        if let c = r.chest { earned += meta.openChest(c, p: &p).gold }
                    } else {
                        meta.lose(level: n, p: &p, now: t)
                        // stuck players spend a booster now and then
                        if p.gems >= 40 && Double.random(in: 0..<1, using: &rng) < 0.3 {
                            let before = p.gems
                            _ = meta.useBooster("sleepPotion", p: &p)
                            gemsSpent += before - p.gems
                        }
                    }
                }
                // spend gold: cheapest upgrade first, keep going while affordable
                while let best = WorkshopID.allCases.compactMap({ w in meta.upgradeCost(w, p).map { (w, $0) } }).min(by: { $0.1 < $1.1 }),
                      p.gold >= best.1 {
                    _ = meta.upgrade(best.0, p: &p)
                    spent += best.1
                }
            }
            for _ in 0..<prof.adsPerDay { meta.adWatched(p: &p) }
            for step in meta.cfg.adLadder {
                if let r = meta.claimLadder(step: step, p: &p) { earned += r.gold; if let c = r.chest { earned += meta.openChest(c, p: &p).gold } }
            }
            for q in p.quests { if let r = meta.claimQuest(q.kind, p: &p) { earned += r.gold; if let c = r.chest { earned += meta.openChest(c, p: &p).gold } } }
            earned += meta.claimAlbums(p: &p).gold
            // prestige when it gives at least 3 runes
            if meta.runesOnPrestige(p) >= 3 { _ = meta.prestige(p: &p, now: now) }
            logs.append(DayLog(day: day, level: p.unlocked, stage: meta.dragonStage(p), gold: p.gold, gems: p.gems,
                               income: meta.totalIncome(p, now: now), cards: p.cards.count, goldEarned: earned,
                               goldSpent: spent, gemsSpent: gemsSpent))
            now = now.addingTimeInterval(86_400)
        }
        return logs
    }

    let casual = Profile(name: "casual", sessionsPerDay: 3, levelsPerSession: 3, winRate: 0.8, adsPerDay: 3)
    let core = Profile(name: "core", sessionsPerDay: 6, levelsPerSession: 5, winRate: 0.88, adsPerDay: 8)
    let whale = Profile(name: "payer", sessionsPerDay: 6, levelsPerSession: 6, winRate: 0.95, adsPerDay: 0)

    func testBotsReport() {
        for prof in [casual, core, whale] {
            let logs = play(prof)
            print("== economy bot \(prof.name)")
            print("day level stage gold gems income/h cards earned spent gemsSpent")
            for l in logs where [1, 2, 3, 7, 14, 30, 45, 60].contains(l.day) {
                print(String(format: "%3d %5d %5d %9.0f %5d %8.0f %5d %10.0f %10.0f %5d",
                             l.day, l.level, l.stage, l.gold, l.gems, l.income, l.cards, l.goldEarned, l.goldSpent, l.gemsSpent))
            }
        }
    }

    func testInvariants() {
        for prof in [casual, core, whale] {
            let logs = play(prof)
            let last = logs.last!
            XCTAssertTrue(logs.allSatisfy { $0.gold >= 0 && $0.gems >= 0 }, "\(prof.name): no negative balances")
            // gold has a sink: most of what is earned gets spent on upgrades
            XCTAssertGreaterThan(last.goldSpent, last.goldEarned * 0.5, "\(prof.name): gold must be spent")
            // the dragon grows, but not all at once
            XCTAssertGreaterThanOrEqual(logs[0].stage, 1)
            XCTAssertLessThan(logs[6].stage, 4, "\(prof.name): ancient dragon too early")
            XCTAssertGreaterThanOrEqual(last.stage, 3, "\(prof.name): dragon should be adult by day 60")
            // not drowning in gems
            XCTAssertLessThan(last.gems, 2500, "\(prof.name): gems pile up, add sinks or cut rewards")
            // stages never go back
            XCTAssertEqual(zip(logs, logs.dropFirst()).filter { $0.0.stage > $0.1.stage }.count, 0)
        }
    }

    func testLivesRegen() {
        let meta = Meta(seed: 1)
        var p = PlayerState()
        let t0 = Date(timeIntervalSince1970: 0)
        for _ in 0..<3 { meta.lose(level: 20, p: &p, now: t0) }
        XCTAssertEqual(p.lives, 2)
        XCTAssertEqual(meta.lives(p, now: t0.addingTimeInterval(31 * 60)).count, 3)
        meta.refreshLives(&p, now: t0.addingTimeInterval(95 * 60))
        XCTAssertEqual(p.lives, 5)
        meta.lose(level: 5, p: &p, now: t0)
        XCTAssertEqual(p.lives, 5, "tutorial levels are free")
    }

    func testWorkshopsOpenAndPay() {
        var meta = Meta(seed: 2)
        var p = PlayerState()
        let t0 = Date(timeIntervalSince1970: 0)
        _ = meta.win(level: 5, stars: 3, items: ["gold_nugget"], p: &p, now: t0)
        XCTAssertEqual(p.workshops["mine"], 1)
        XCTAssertEqual(p.cards["gold_nugget"], 1)
        let g = meta.pending(p, now: t0.addingTimeInterval(3600))
        XCTAssertEqual(g, 60, accuracy: 1)
        XCTAssertEqual(meta.pending(p, now: t0.addingTimeInterval(20 * 3600)), 60 * 8, accuracy: 1, "8 hour cap")
    }

    func testConfigOverride() {
        let c = EconomyConfig.from(json: "{\"maxLives\": 7, \"unknown\": 1}")
        XCTAssertEqual(c.maxLives, 7)
        XCTAssertEqual(c.lifeRegenMinutes, 30)
        XCTAssertEqual(EconomyConfig.from(json: "garbage").maxLives, 5)
    }

    func testStateRoundTrip() throws {
        var meta = Meta(seed: 3)
        var p = PlayerState()
        _ = meta.win(level: 10, stars: 2, items: ["copper_ore"], p: &p, now: Date(timeIntervalSince1970: 1_000))
        let data = try JSONEncoder().encode(p)
        XCTAssertEqual(try JSONDecoder().decode(PlayerState.self, from: data), p)
    }
}
