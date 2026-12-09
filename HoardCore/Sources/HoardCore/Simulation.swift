import Foundation

/// Rule constants. Values match tools/levelgen/sim.py (the reference implementation).
public enum Rules {
    /// an item that cannot move for this many ticks falls off the belt (noise)
    public static let jamLimit = 6
    /// noise points that wake the dragon: the level is lost
    public static let wakeLimit = 3
    public static let maxTicks = 600
    /// a furnace holds at most this much coal
    public static let fuelCapacity = 3
}

/// One item riding the belts.
public struct MovingItem: Hashable, Sendable {
    public let id: Int
    public let item: String
    public var cell: Cell
    /// direction it travelled to get here
    public var dir: Dir
    public var jam: Int
}

/// Things the board view animates and sounds play on.
public enum SimEventKind: String, Sendable {
    case emit, deliver, portal, junk, spill, burn, jam
    /// true when the event raises the dragon's waking meter
    public var isNoise: Bool { self == .junk || self == .spill || self == .burn || self == .jam }
}

public struct SimEvent: Hashable, Sendable {
    public let tick: Int
    public let kind: SimEventKind
    public let cell: Cell
    public let item: String
}

/// Live state of a station.
public struct StationState: Sendable {
    public let spec: StationSpec
    public var queue: [String]
    public var nextEmit: Int
    /// product being made and ticks left
    public var busy: (item: String, left: Int)?
    /// finished product waiting to leave
    public var out: String?
    /// mixer ingredients that arrived
    public var buffer: [String: Int] = [:]
    public var fuel = 0

    init(_ s: StationSpec) {
        spec = s
        queue = s.emit ?? []
        nextEmit = s.delay ?? 0
    }

    var kind: StationKind { spec.kind }
    var interval: Int { spec.interval ?? 2 }
    var time: Int { spec.time ?? 2 }
    var recipes: [Recipe] { spec.recipes ?? [] }

    /// can this station EVER take the item?
    func takes(_ item: String) -> Bool {
        if kind.isSink { return true }
        if kind == .source { return false }
        if let f = spec.fuel, f == item { return true }
        return recipes.contains { $0.inputs.contains(item) }
    }

    /// can it take it right now?
    func roomFor(_ item: String) -> Bool {
        if kind.isSink { return true }
        if let f = spec.fuel, f == item { return fuel < Rules.fuelCapacity }
        if busy != nil || out != nil { return false }
        if kind == .mixer { return (buffer[item] ?? 0) == 0 }
        return true
    }

    mutating func accept(_ item: String) {
        if let f = spec.fuel, f == item {
            fuel += 1
            return
        }
        if kind == .mixer {
            buffer[item] = 1
            for r in recipes where r.inputs.allSatisfy({ (buffer[$0] ?? 0) > 0 }) {
                for i in r.inputs { buffer[i] = 0 }
                busy = (r.output, time)
                break
            }
            return
        }
        if let r = recipes.first(where: { $0.inputs.contains(item) }) {
            busy = (r.output, time)
        }
    }

    mutating func step() {
        guard var b = busy else { return }
        if spec.fuel != nil && fuel == 0 { return }   // furnace waits for coal
        b.left -= 1
        if b.left <= 0 {
            if spec.fuel != nil { fuel -= 1 }
            out = b.item
            busy = nil
        } else {
            busy = b
        }
    }

    /// 0...1 progress of the current job (for the UI)
    public var progress: Double {
        guard let b = busy else { return out == nil ? 0 : 1 }
        return 1 - Double(b.left) / Double(max(1, time))
    }
}

/// Deterministic factory simulation. A line-by-line port of tools/levelgen/sim.py.
public final class Simulation {
    public enum Outcome { case move, absorb, block, spill, branch }

    /// solver branch point: an item reached an empty placeable cell, or hit a placed belt from another side
    public enum BranchEvent: Equatable {
        case empty(Cell, Dir)
        case side(Cell, Dir)
    }

    public let level: Level
    public private(set) var placements: [Cell: Piece]
    public private(set) var items: [MovingItem] = []
    public private(set) var stations: [Cell: StationState] = [:]
    public private(set) var delivered: [String: Int] = [:]
    public private(set) var noise = 0
    public private(set) var tick = 0
    public private(set) var events: [SimEvent] = []
    public private(set) var branch: BranchEvent?

    // solver-only
    let lazy: Bool
    let entry: [Cell: Dir]
    let mergeOK: Set<Cell>

    private var nextID = 0
    private var splitState: [Cell: Int] = [:]
    private let fixed: [Cell: Piece]
    private let terrainFlat: [Terrain]
    private let stationOrder: [Cell]       // reading order, for station output
    private let placeableCells: Set<Cell>

    public init(level: Level, placements: [Cell: Piece], lazy: Bool = false,
                entry: [Cell: Dir] = [:], mergeOK: Set<Cell> = []) {
        self.level = level
        self.placements = placements
        self.lazy = lazy
        self.entry = entry
        self.mergeOK = mergeOK
        self.fixed = level.fixedMap
        var t: [Terrain] = []
        t.reserveCapacity(level.w * level.h)
        for row in level.terrain { for ch in row { t.append(Terrain(rawValue: ch) ?? .rock) } }
        self.terrainFlat = t
        var st: [Cell: StationState] = [:]
        for s in level.stations { st[s.cell] = StationState(s) }
        self.stations = st
        self.stationOrder = st.keys.sorted()
        var pc = Set<Cell>()
        for y in 0..<level.h { for x in 0..<level.w {
            let c = Cell(x, y)
            if t[y * level.w + x] == .floor && fixed[c] == nil && st[c] == nil { pc.insert(c) }
        } }
        self.placeableCells = pc
    }

    // MARK: helpers

    func inBounds(_ c: Cell) -> Bool { c.x >= 0 && c.y >= 0 && c.x < level.w && c.y < level.h }

    func terrain(_ c: Cell) -> Terrain { inBounds(c) ? terrainFlat[c.y * level.w + c.x] : .rock }

    public func piece(at c: Cell) -> Piece? { fixed[c] ?? placements[c] }

    /// where an item standing on `c` (arrived travelling `d`) goes next
    public func exitDir(_ c: Cell, _ d: Dir) -> Dir {
        guard let p = piece(at: c) else { return d }
        switch p.type {
        case .belt: return p.dir
        case .bridge: return d
        case .splitter: return (splitState[c] ?? 0) == 0 ? p.dir.turnedLeft : p.dir.turnedRight
        }
    }

    struct Slot: Hashable { let x: Int, y: Int, axis: Int }

    /// occupancy key: a bridge holds one item per axis
    func slot(_ c: Cell, _ d: Dir) -> Slot {
        if let p = piece(at: c), p.type == .bridge { return Slot(x: c.x, y: c.y, axis: d.axis) }
        return Slot(x: c.x, y: c.y, axis: 0)
    }

    func tryEnter(_ c: Cell, _ d: Dir, _ item: String) -> Outcome {
        if !inBounds(c) { return .spill }
        if let s = stations[c] {
            if !s.takes(item) { return .spill }
            return s.roomFor(item) ? .absorb : .block
        }
        if terrain(c) != .floor { return .spill }
        guard let p = piece(at: c) else {
            return (lazy && placeableCells.contains(c)) ? .branch : .spill
        }
        if p.type == .belt && p.dir == d.opposite { return .block }
        if p.type == .splitter && p.dir != d { return .block }
        return .move
    }

    func setNoise(_ v: Int) { noise = v }

    func addNoise(_ kind: SimEventKind, _ c: Cell, _ item: String) {
        noise += 1
        events.append(SimEvent(tick: tick, kind: kind, cell: c, item: item))
    }

    func deliver(to c: Cell, _ item: String) {
        guard var s = stations[c] else { return }
        if s.kind == .hoard || s.kind == .chest {
            let wants = s.spec.wants ?? Array(level.orders.keys)
            if wants.contains(item) && level.orders[item] != nil {
                delivered[item, default: 0] += 1
                events.append(SimEvent(tick: tick, kind: .deliver, cell: c, item: item))
            } else {
                addNoise(.junk, c, item)
            }
        } else if s.kind == .portal {
            events.append(SimEvent(tick: tick, kind: .portal, cell: c, item: item))
        } else {
            s.accept(item)
            stations[c] = s
        }
    }

    func afterLeave(_ c: Cell) {
        if let p = piece(at: c), p.type == .splitter {
            splitState[c] = 1 - (splitState[c] ?? 0)
        }
    }

    // MARK: state

    public var ordersDone: Bool {
        level.orders.allSatisfy { (delivered[$0.key] ?? 0) >= $0.value }
    }

    public var isFinished: Bool {
        if ordersDone || noise >= Rules.wakeLimit || branch != nil { return true }
        if tick >= Rules.maxTicks { return true }
        if let b = level.breath, tick >= b { return true }
        let busy = stations.values.contains { !$0.queue.isEmpty || $0.busy != nil || $0.out != nil }
        return items.isEmpty && !busy
    }

    public var won: Bool {
        ordersDone && noise < Rules.wakeLimit && (level.breath == nil || tick <= level.breath!)
    }

    // MARK: one tick

    public func step() {
        tick += 1
        for c in stationOrder { stations[c]!.step() }

        // 1) items move, oldest first, repeated so that a whole queue moves together
        var occ: [Slot: Int] = [:]          // slot -> item id
        for it in items { occ[slot(it.cell, it.dir)] = it.id }
        var index: [Int: Int] = [:]         // id -> position in items
        for (i, it) in items.enumerated() { index[it.id] = i }
        var moved = Set<Int>()
        var gone = Set<Int>()
        let order = items.map(\.id).sorted()
        var changed = true
        while changed && branch == nil {
            changed = false
            for id in order {
                if moved.contains(id) || gone.contains(id) { continue }
                let i = index[id]!
                let it = items[i]
                let nd = exitDir(it.cell, it.dir)
                let target = it.cell.moved(nd)
                let r = tryEnter(target, nd, it.item)
                switch r {
                case .branch:
                    branch = .empty(target, nd)
                    return
                case .block:
                    continue
                case .move:
                    let key = slot(target, nd)
                    if occ[key] != nil { continue }
                    if lazy, let e = entry[target], e != nd, !mergeOK.contains(target) {
                        branch = .side(target, nd)
                        return
                    }
                    occ[slot(it.cell, it.dir)] = nil
                    afterLeave(it.cell)
                    items[i].cell = target
                    items[i].dir = nd
                    items[i].jam = 0
                    occ[key] = id
                    moved.insert(id)
                    changed = true
                case .absorb, .spill:
                    occ[slot(it.cell, it.dir)] = nil
                    afterLeave(it.cell)
                    gone.insert(id)
                    changed = true
                    if r == .absorb {
                        deliver(to: target, it.item)
                    } else {
                        let kind: SimEventKind = (inBounds(target) && terrain(target) == .lava) ? .burn : .spill
                        addNoise(kind, target, it.item)
                    }
                }
            }
        }
        items.removeAll { gone.contains($0.id) }

        // 2) jammed items fall off
        for i in items.indices where !moved.contains(items[i].id) { items[i].jam += 1 }
        for it in items where it.jam >= Rules.jamLimit { addNoise(.jam, it.cell, it.item) }
        items.removeAll { $0.jam >= Rules.jamLimit }
        occ = [:]
        for it in items { occ[slot(it.cell, it.dir)] = it.id }

        // 3) stations output, sources emit (reading order)
        for c in stationOrder {
            var s = stations[c]!
            if s.kind == .source, !s.queue.isEmpty, tick >= s.nextEmit, s.out == nil {
                s.out = s.queue.removeFirst()
                s.nextEmit = tick + s.interval
            }
            stations[c] = s
            guard let product = s.out else { continue }
            let d = s.spec.outDir
            let target = c.moved(d)
            let r = tryEnter(target, d, product)
            switch r {
            case .branch:
                branch = .empty(target, d)
                return
            case .block:
                continue
            case .move:
                let key = slot(target, d)
                if occ[key] != nil { continue }
                if lazy, let e = entry[target], e != d, !mergeOK.contains(target) {
                    branch = .side(target, d)
                    return
                }
                let it = MovingItem(id: nextID, item: product, cell: target, dir: d, jam: 0)
                nextID += 1
                items.append(it)
                occ[key] = it.id
            case .absorb:
                deliver(to: target, product)
            case .spill:
                addNoise(.spill, target, product)
            }
            events.append(SimEvent(tick: tick, kind: .emit, cell: c, item: product))
            stations[c]!.out = nil
        }
    }

    @discardableResult
    public func run() -> Simulation {
        while !isFinished { step() }
        return self
    }
}
