import Foundation

/// Everything the player does on one level: put pieces down, rotate, pick up, run, read the result.
/// UI-free; the SpriteKit board observes it.
public final class PuzzleSession {
    public enum Phase: Equatable { case building, running, won(stars: Int), lost(LossReason) }
    public enum LossReason: Equatable { case dragonWoke, outOfBreath, ordersNotMet }

    public let level: Level
    public private(set) var placements: [Cell: Piece] = [:]
    public private(set) var phase: Phase = .building
    public private(set) var sim: Simulation?
    /// undo stack of board states
    private var history: [[Cell: Piece]] = []
    /// extra pieces granted by a booster ("+1 belt")
    public private(set) var bonus: [PieceType: Int] = [:]
    /// sleeping potion: the dragon ignores noise for this run
    public var sleepPotion = false
    /// first levels are a tutorial: the dragon can grumble but never wakes up
    public var forgiving: Bool { level.id <= 10 }

    public init(level: Level) { self.level = level }

    // MARK: inventory

    public func used(_ t: PieceType) -> Int { placements.values.filter { $0.type == t }.count }
    public func available(_ t: PieceType) -> Int { level.inventoryCount(t) + (bonus[t] ?? 0) - used(t) }
    public var piecesUsed: Int { placements.count }

    public func grant(_ t: PieceType, _ n: Int = 1) { bonus[t, default: 0] += n }

    // MARK: editing

    public func canPlace(_ t: PieceType, at c: Cell) -> Bool {
        phase == .building && level.placeable(c) && placements[c] == nil && available(t) > 0
    }

    @discardableResult
    public func place(_ t: PieceType, at c: Cell, dir: Dir) -> Bool {
        guard canPlace(t, at: c) else { return false }
        history.append(placements)
        placements[c] = Piece(t, dir)
        return true
    }

    /// tap on a placed piece: turn clockwise
    @discardableResult
    public func rotate(at c: Cell) -> Bool {
        guard phase == .building, var p = placements[c] else { return false }
        history.append(placements)
        p.dir = p.dir.turnedRight
        placements[c] = p
        return true
    }

    @discardableResult
    public func remove(at c: Cell) -> Piece? {
        guard phase == .building, let p = placements[c] else { return nil }
        history.append(placements)
        placements[c] = nil
        return p
    }

    @discardableResult
    public func move(from a: Cell, to b: Cell) -> Bool {
        guard phase == .building, let p = placements[a], level.placeable(b), placements[b] == nil else { return false }
        history.append(placements)
        placements[a] = nil
        placements[b] = p
        return true
    }

    @discardableResult
    public func undo() -> Bool {
        guard phase == .building, let last = history.popLast() else { return false }
        placements = last
        return true
    }

    public func clear() {
        guard phase == .building, !placements.isEmpty else { return }
        history.append(placements)
        placements = [:]
    }

    /// dashed preview of where the next item would go from a station/belt (UI draws arrows)
    public func previewPath(from start: Cell, limit: Int = 40) -> [Cell] {
        let s = Simulation(level: level, placements: placements)
        var out: [Cell] = []
        var c = start
        var d: Dir
        if let st = level.stationMap[start] { d = st.outDir } else if let p = s.piece(at: start) { d = p.dir } else { return [] }
        var seen = Set<String>()
        for _ in 0..<limit {
            let nd = s.piece(at: c).map { _ in s.exitDir(c, d) } ?? d
            let n = c.moved(nd)
            let key = "\(n.x),\(n.y),\(nd.rawValue)"
            if seen.contains(key) { break }
            seen.insert(key)
            out.append(n)
            if !level.inBounds(n) || level.stationMap[n] != nil || s.piece(at: n) == nil { break }
            c = n; d = nd
        }
        return out
    }

    /// direction a new piece on `c` should face: continue the flow that comes into the cell,
    /// turning toward a neighbour that can take the item if there is one
    public func suggestedDir(at c: Cell) -> Dir {
        let s = Simulation(level: level, placements: placements)
        let stations = level.stationMap
        var incoming: Dir?
        for d in Dir.allCases {
            let back = c.moved(d.opposite)
            if let st = stations[back], st.kind != .hoard, st.kind != .chest, st.kind != .portal, st.outDir == d {
                incoming = d; break
            }
            if let p = s.piece(at: back), p.type != .splitter, s.exitDir(back, d) == d {
                incoming = d; break
            }
        }
        func score(_ d: Dir) -> Int {
            let t = c.moved(d)
            if let st = stations[t] { return st.kind == .source ? 0 : 3 }
            if let p = s.piece(at: t) {
                if p.type == .belt && p.dir == d.opposite { return 0 }
                if p.type == .splitter && p.dir != d { return 0 }
                return 2
            }
            return level.placeable(t) ? 1 : 0
        }
        let candidates: [Dir]
        if let d = incoming {
            candidates = [d, d.turnedLeft, d.turnedRight]
        } else {
            candidates = [.up, .right, .left, .down]
        }
        var best = candidates[0]
        var bestScore = -1
        for d in candidates {
            let sc = score(d)
            if sc > bestScore { best = d; bestScore = sc }
        }
        return best
    }

    // MARK: running

    /// "Запуск": creates the simulation. Call `tick()` on a timer (or `runToEnd()`).
    public func start() {
        guard phase == .building else { return }
        sim = Simulation(level: level, placements: placements)
        phase = .running
    }

    /// advances one tick; returns the events of this tick for animation
    @discardableResult
    public func tick() -> [SimEvent] {
        guard phase == .running, let sim = sim else { return [] }
        let before = sim.events.count
        sim.step()
        if (forgiving || sleepPotion) && sim.noise >= Rules.wakeLimit {
            // the dragon only grumbles: noise is capped below waking
            sim.calmDown(to: Rules.wakeLimit - 1)
        }
        if sim.isFinished { finish() }
        return Array(sim.events[before...])
    }

    public func runToEnd() {
        if phase == .building { start() }
        while phase == .running { tick() }
    }

    private func finish() {
        guard let sim = sim else { return }
        if sim.won {
            phase = .won(stars: Stars.count(piecesUsed: piecesUsed, par: level.par, noise: sim.noise))
        } else if sim.noise >= Rules.wakeLimit {
            phase = .lost(.dragonWoke)
        } else if let b = level.breath, sim.tick >= b {
            phase = .lost(.outOfBreath)
        } else {
            phase = .lost(.ordersNotMet)
        }
    }

    /// back to building after a run (keeps the pieces)
    public func reset() {
        sim = nil
        phase = .building
    }

    /// "Сонное зелье"/rescue: continue after the dragon woke (lost) - same board, back to building
    public func rescue() {
        reset()
        sleepPotion = true
    }

    // MARK: hints

    /// a correct piece the player has not placed yet (from the minimal solution)
    public func hint() -> (Cell, Piece)? {
        let sol = level.solutionMap
        // prefer a solution piece whose cell is empty; if the player blocked it, tell them to remove theirs
        for c in sol.keys.sorted() where placements[c] != sol[c] {
            return (c, sol[c]!)
        }
        return nil
    }
}

public enum Stars {
    /// 3 stars: as few pieces as the solver's minimum and the dragon never stirred;
    /// 2 stars: at most 2 pieces over par; 1 star: solved.
    public static func count(piecesUsed: Int, par: Int, noise: Int) -> Int {
        if piecesUsed <= par && noise == 0 { return 3 }
        if piecesUsed <= par + 2 { return 2 }
        return 1
    }
}

extension Simulation {
    /// used by the tutorial and the sleeping potion: the dragon never wakes
    func calmDown(to value: Int) {
        setNoise(min(noise, value))
    }
}
