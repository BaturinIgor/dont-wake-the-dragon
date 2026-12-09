import XCTest
@testable import HoardCore

private struct Expect: Decodable {
    struct Run: Decodable {
        let won: Bool
        let tick: Int
        let noise: Int
        let delivered: [String: Int]
        let events: Int?
    }
    let id: Int
    let solved: Run
    let empty: Run
    let par: Int?
}

private let expectations: [Expect] = {
    let url = Bundle.module.url(forResource: "expect", withExtension: "json")!
    return try! JSONDecoder().decode([Expect].self, from: Data(contentsOf: url))
}()

final class LevelPackTests: XCTestCase {
    func testPackLoads() {
        XCTAssertGreaterThanOrEqual(LevelPack.count, 150)
        XCTAssertEqual(LevelPack.level(1)?.id, 1)
        XCTAssertNil(LevelPack.level(0))
    }

    /// The Swift simulation must give exactly what the Python reference gave, on every level.
    func testSimulationMatchesReference() {
        XCTAssertEqual(expectations.count, LevelPack.count)
        for e in expectations {
            let lv = LevelPack.level(e.id)!
            let a = Simulation(level: lv, placements: lv.solutionMap).run()
            XCTAssertEqual(a.won, e.solved.won, "level \(e.id) solution won")
            XCTAssertEqual(a.tick, e.solved.tick, "level \(e.id) solution ticks")
            XCTAssertEqual(a.noise, e.solved.noise, "level \(e.id) solution noise")
            XCTAssertEqual(a.delivered, e.solved.delivered, "level \(e.id) delivered")
            if let n = e.solved.events { XCTAssertEqual(a.events.count, n, "level \(e.id) events") }
            let b = Simulation(level: lv, placements: [:]).run()
            XCTAssertEqual(b.won, e.empty.won, "level \(e.id) empty won")
            XCTAssertEqual(b.tick, e.empty.tick, "level \(e.id) empty ticks")
            XCTAssertEqual(b.noise, e.empty.noise, "level \(e.id) empty noise")
        }
    }

    func testEveryLevelIsSolvableAndNotFree() {
        for lv in LevelPack.all {
            let a = Simulation(level: lv, placements: lv.solutionMap).run()
            XCTAssertTrue(a.won, "level \(lv.id) solution must win")
            XCTAssertEqual(a.noise, 0, "level \(lv.id) solution must be clean")
            XCTAssertEqual(lv.solution.count, lv.par, "level \(lv.id) solution size = par")
            XCTAssertLessThanOrEqual(lv.par, lv.totalPieces, "level \(lv.id) enough pieces")
            XCTAssertFalse(Simulation(level: lv, placements: [:]).run().won, "level \(lv.id) must need pieces")
        }
    }

    func testSolverFindsPar() {
        for e in expectations where e.par != nil {
            let lv = LevelPack.level(e.id)!
            let r = Solver(level: lv).solve()
            XCTAssertFalse(r.capped, "level \(e.id) solver capped")
            XCTAssertEqual(r.par, e.par, "level \(e.id) par")
        }
    }

    func testMechanicsCurve() {
        XCTAssertEqual(LevelPack.level(1)?.mechanic, "raw")
        XCTAssertEqual(LevelPack.level(11)?.mechanic, "furnace")
        XCTAssertEqual(LevelPack.level(61)?.mechanic, "splitter")
        XCTAssertEqual(LevelPack.level(121)?.mechanic, "bridge")
        XCTAssertTrue(LevelPack.level(10)!.boss)
        XCTAssertEqual(LevelPack.difficulty(10), .boss)
        XCTAssertEqual(LevelPack.difficulty(15), .hard)
        XCTAssertEqual(LevelPack.difficulty(7), .normal)
    }
}

final class RulesTests: XCTestCase {
    /// source at the bottom, hoard at the top, two-cell gap
    private func straightLevel(gap: Bool = true) -> Level {
        let json = """
        {"id":999,"w":5,"h":6,"terrain":[".....",".....",".....",".....",".....","....."],
         "fixed":[{"x":2,"y":4,"t":"belt","dir":0},{"x":2,"y":1,"t":"belt","dir":0}],
         "stations":[{"x":2,"y":5,"kind":"source","dir":0,"emit":["gold_nugget","gold_nugget","gold_nugget"]},
                     {"x":2,"y":0,"kind":"hoard"}],
         "orders":{"gold_nugget":3},"inventory":{"belt":3},"par":2,
         "solution":[{"x":2,"y":3,"t":"belt","dir":0},{"x":2,"y":2,"t":"belt","dir":0}],
         "mechanic":"raw","boss":false}
        """
        return try! JSONDecoder().decode(Level.self, from: Data(json.utf8))
    }

    func testGapSpillsAndWakesDragon() {
        let s = Simulation(level: straightLevel(), placements: [:]).run()
        XCTAssertFalse(s.won)
        XCTAssertEqual(s.noise, 3)
        XCTAssertTrue(s.events.contains { $0.kind == .spill })
    }

    func testFilledGapWins() {
        let lv = straightLevel()
        let s = Simulation(level: lv, placements: lv.solutionMap).run()
        XCTAssertTrue(s.won)
        XCTAssertEqual(s.delivered["gold_nugget"], 3)
        XCTAssertEqual(s.noise, 0)
    }

    func testHeadOnBeltJamsThenFalls() {
        let lv = straightLevel()
        let s = Simulation(level: lv, placements: [Cell(2, 3): Piece(.belt, .down), Cell(2, 2): Piece(.belt, .up)]).run()
        XCTAssertFalse(s.won)
        XCTAssertTrue(s.events.contains { $0.kind == .jam })
    }

    func testSolverOnSmallLevel() {
        let r = Solver(level: straightLevel()).solve()
        XCTAssertEqual(r.par, 2)
        XCTAssertFalse(r.capped)
    }

    func testSessionFlow() {
        let lv = straightLevel()
        let ses = PuzzleSession(level: lv)
        XCTAssertEqual(ses.available(.belt), 3)
        XCTAssertTrue(ses.place(.belt, at: Cell(2, 3), dir: .right))
        XCTAssertTrue(ses.rotate(at: Cell(2, 3)))       // right -> down
        XCTAssertTrue(ses.rotate(at: Cell(2, 3)))       // down -> left
        XCTAssertTrue(ses.rotate(at: Cell(2, 3)))       // left -> up
        XCTAssertEqual(ses.placements[Cell(2, 3)], Piece(.belt, .up))
        XCTAssertFalse(ses.place(.belt, at: Cell(2, 4), dir: .up), "fixed cell")
        XCTAssertTrue(ses.place(.belt, at: Cell(2, 2), dir: .up))
        XCTAssertEqual(ses.available(.belt), 1)
        XCTAssertTrue(ses.undo())
        XCTAssertEqual(ses.available(.belt), 2)
        XCTAssertTrue(ses.place(.belt, at: Cell(2, 2), dir: .up))
        ses.runToEnd()
        XCTAssertEqual(ses.phase, .won(stars: 3))
    }

    func testStars() {
        XCTAssertEqual(Stars.count(piecesUsed: 3, par: 3, noise: 0), 3)
        XCTAssertEqual(Stars.count(piecesUsed: 3, par: 3, noise: 1), 2)
        XCTAssertEqual(Stars.count(piecesUsed: 5, par: 3, noise: 0), 2)
        XCTAssertEqual(Stars.count(piecesUsed: 6, par: 3, noise: 0), 1)
    }

    func testTutorialDragonNeverWakes() {
        let lv = LevelPack.level(1)!
        let ses = PuzzleSession(level: lv)
        ses.runToEnd()
        if case .lost(let why) = ses.phase { XCTAssertNotEqual(why, .dragonWoke) } else { XCTFail("must lose without pieces") }
    }

    func testHintGivesSolutionPiece() {
        let lv = LevelPack.level(20)!
        let ses = PuzzleSession(level: lv)
        guard let h = ses.hint() else { return XCTFail("no hint") }
        XCTAssertEqual(lv.solutionMap[h.0], h.1)
    }

    func testPreviewPathFollowsBelts() {
        let lv = straightLevel()
        let ses = PuzzleSession(level: lv)
        ses.place(.belt, at: Cell(2, 3), dir: .up)
        let path = ses.previewPath(from: Cell(2, 5))
        XCTAssertEqual(Array(path.prefix(3)), [Cell(2, 4), Cell(2, 3), Cell(2, 2)])
    }
}

final class SuggestTests: XCTestCase {
    func testSuggestContinuesFlowTowardHoard() {
        let lv = LevelPack.level(1)!
        let ses = PuzzleSession(level: lv)
        // every solution piece of level 1 should be guessed right by the default direction
        for p in lv.solution {
            XCTAssertEqual(ses.suggestedDir(at: p.cell), p.dir, "cell \(p.cell)")
        }
    }
}
