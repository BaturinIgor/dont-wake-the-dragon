import Foundation

/// Finds the minimum number of pieces that solves a level without any noise (the level's par).
/// Lazy search: a piece is only tried on a cell an item actually reaches. Port of tools/levelgen/solver.py.
public final class Solver {
    public struct Result {
        public let par: Int?
        public let placements: [Cell: Piece]
        /// true if the node budget ran out (the answer may not be minimal)
        public let capped: Bool
    }

    let level: Level
    let maxNodes: Int
    private(set) var nodes = 0
    private var best: Int?
    private var bestPlacements: [Cell: Piece] = [:]

    public init(level: Level, maxNodes: Int = 60_000) {
        self.level = level
        self.maxNodes = maxNodes
    }

    /// `start`: pieces the player already put down (hint system: solve from the current board)
    public func solve(start: [Cell: Piece] = [:]) -> Result {
        var inv: [PieceType: Int] = [:]
        for t in PieceType.allCases { inv[t] = level.inventoryCount(t) }
        dfs(start, [:], [], inv)
        return Result(par: best, placements: bestPlacements, capped: nodes >= maxNodes)
    }

    private func dfs(_ pl: [Cell: Piece], _ entry: [Cell: Dir], _ mergeOK: Set<Cell>, _ inv: [PieceType: Int]) {
        if nodes >= maxNodes { return }
        nodes += 1
        let n = pl.count
        if let b = best, n >= b { return }
        let sim = Simulation(level: level, placements: pl, lazy: true, entry: entry, mergeOK: mergeOK).run()
        guard let ev = sim.branch else {
            if sim.won && sim.noise == 0 {
                best = n
                bestPlacements = pl
            }
            return
        }
        switch ev {
        case let .empty(c, d):
            if let b = best, n + 1 >= b { return }
            var opts: [Piece] = []
            if (inv[.belt] ?? 0) > 0 { opts += [Piece(.belt, d), Piece(.belt, d.turnedLeft), Piece(.belt, d.turnedRight)] }
            if (inv[.splitter] ?? 0) > 0 { opts.append(Piece(.splitter, d)) }
            if (inv[.bridge] ?? 0) > 0 { opts.append(Piece(.bridge, d)) }
            for p in opts {
                var pl2 = pl; pl2[c] = p
                var en2 = entry; en2[c] = d
                var inv2 = inv; inv2[p.type, default: 0] -= 1
                dfs(pl2, en2, mergeOK, inv2)
            }
        case let .side(c, _):
            dfs(pl, entry, mergeOK.union([c]), inv)
            if let p = pl[c], p.type == .belt, p.dir == entry[c], (inv[.bridge] ?? 0) > 0 {
                var pl2 = pl; pl2[c] = Piece(.bridge, p.dir)
                var inv2 = inv
                inv2[.bridge, default: 0] -= 1
                inv2[.belt, default: 0] += 1
                dfs(pl2, entry, mergeOK.union([c]), inv2)
            }
        }
    }
}
