import XCTest
import HoardCore
@testable import DontWakeTheDragon

@MainActor
final class AppSmokeTests: XCTestCase {
    func testLevelControllerPlacesAndRotates() {
        let c = LevelController(level: 1)
        let p = c.level.solution[0]
        c.tap(p.cell)
        XCTAssertNotNil(c.session.placements[p.cell])
        XCTAssertEqual(c.session.placements[p.cell]?.dir, p.dir, "smart default direction")
        c.tap(p.cell)
        XCTAssertEqual(c.session.placements[p.cell]?.dir, p.dir.turnedRight)
        c.pickUp(p.cell)
        XCTAssertNil(c.session.placements[p.cell])
    }

    func testSolutionWinsThroughSession() {
        for n in [1, 11, 31, 61, 91, 121, 151, 201, 251] {
            let c = LevelController(level: n)
            for p in c.level.solution { c.session.place(p.t, at: p.cell, dir: p.dir) }
            c.session.runToEnd()
            if case .won = c.session.phase {} else { XCTFail("level \(n) not won: \(c.session.phase)") }
        }
    }

    func testSceneGeometryRoundTrip() {
        let c = LevelController(level: 5)
        for y in 0..<c.level.h { for x in 0..<c.level.w {
            XCTAssertEqual(c.scene.cell(at: c.scene.point(Cell(x, y))), Cell(x, y))
        } }
    }
}
