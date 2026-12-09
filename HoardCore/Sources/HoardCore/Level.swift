import Foundation

// MARK: - Geometry

/// Grid directions. x grows to the right, y grows DOWN (row 0 is the top, where the dragon sleeps).
public enum Dir: Int, Codable, CaseIterable, Sendable {
    case up = 0, right = 1, down = 2, left = 3

    public var dx: Int { [0, 1, 0, -1][rawValue] }
    public var dy: Int { [-1, 0, 1, 0][rawValue] }
    public var opposite: Dir { Dir(rawValue: (rawValue + 2) % 4)! }
    /// turn counter-clockwise (the splitter's first output)
    public var turnedLeft: Dir { Dir(rawValue: (rawValue + 3) % 4)! }
    /// turn clockwise (tap on a piece rotates it this way)
    public var turnedRight: Dir { Dir(rawValue: (rawValue + 1) % 4)! }
    /// 0 for vertical travel, 1 for horizontal
    public var axis: Int { rawValue % 2 }
}

public struct Cell: Hashable, Codable, Sendable, Comparable {
    public var x: Int
    public var y: Int
    public init(_ x: Int, _ y: Int) { self.x = x; self.y = y }
    public func moved(_ d: Dir) -> Cell { Cell(x + d.dx, y + d.dy) }
    /// reading order (row by row), used wherever the rules need a stable order
    public static func < (a: Cell, b: Cell) -> Bool { a.y != b.y ? a.y < b.y : a.x < b.x }
}

// MARK: - Pieces

public enum PieceType: String, Codable, CaseIterable, Sendable {
    case belt, splitter, bridge
}

public struct Piece: Hashable, Codable, Sendable {
    public var type: PieceType
    public var dir: Dir
    public init(_ type: PieceType, _ dir: Dir) { self.type = type; self.dir = dir }
}

public enum Terrain: Character, Sendable {
    case floor = ".", rock = "#", lava = "~"
}

// MARK: - Stations

public enum StationKind: String, Codable, Sendable, CaseIterable {
    case source, furnace, anvil, jeweler, polisher, coinpress, mixer, hoard, chest, portal

    /// sinks swallow anything (a wrong item is "junk" and annoys the dragon)
    public var isSink: Bool { self == .hoard || self == .chest || self == .portal }
}

public struct Recipe: Codable, Hashable, Sendable {
    public var inputs: [String]
    public var output: String

    enum CodingKeys: String, CodingKey { case inputs = "in", output = "out" }

    public init(inputs: [String], output: String) { self.inputs = inputs; self.output = output }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        if let one = try? c.decode(String.self, forKey: .inputs) {
            inputs = [one]
        } else {
            inputs = try c.decode([String].self, forKey: .inputs)
        }
        output = try c.decode(String.self, forKey: .output)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        if inputs.count == 1 { try c.encode(inputs[0], forKey: .inputs) } else { try c.encode(inputs, forKey: .inputs) }
        try c.encode(output, forKey: .output)
    }
}

public struct StationSpec: Codable, Hashable, Sendable {
    public var x: Int
    public var y: Int
    public var kind: StationKind
    public var dir: Dir?
    public var emit: [String]?
    public var interval: Int?
    public var delay: Int?
    public var recipes: [Recipe]?
    public var time: Int?
    public var fuel: String?
    public var wants: [String]?

    public var cell: Cell { Cell(x, y) }
    public var outDir: Dir { dir ?? .up }

    public init(x: Int, y: Int, kind: StationKind, dir: Dir? = nil, emit: [String]? = nil, interval: Int? = nil,
                delay: Int? = nil, recipes: [Recipe]? = nil, time: Int? = nil, fuel: String? = nil, wants: [String]? = nil) {
        self.x = x; self.y = y; self.kind = kind; self.dir = dir; self.emit = emit; self.interval = interval
        self.delay = delay; self.recipes = recipes; self.time = time; self.fuel = fuel; self.wants = wants
    }
}

public struct PlacedPiece: Codable, Hashable, Sendable {
    public var x: Int
    public var y: Int
    public var t: PieceType
    public var dir: Dir
    public var cell: Cell { Cell(x, y) }
    public var piece: Piece { Piece(t, dir) }
    public init(cell: Cell, piece: Piece) { x = cell.x; y = cell.y; t = piece.type; dir = piece.dir }
}

// MARK: - Level

public struct Level: Codable, Sendable, Identifiable {
    public var id: Int
    public var w: Int
    public var h: Int
    public var terrain: [String]
    public var fixed: [PlacedPiece]
    public var stations: [StationSpec]
    public var orders: [String: Int]
    public var inventory: [String: Int]
    public var breath: Int?
    public var par: Int
    public var solution: [PlacedPiece]
    public var mechanic: String
    public var boss: Bool

    public func terrainAt(_ c: Cell) -> Terrain {
        guard inBounds(c) else { return .rock }
        let row = Array(terrain[c.y])
        return Terrain(rawValue: row[c.x]) ?? .rock
    }

    public func inBounds(_ c: Cell) -> Bool { c.x >= 0 && c.y >= 0 && c.x < w && c.y < h }

    public var fixedMap: [Cell: Piece] {
        var m: [Cell: Piece] = [:]
        for p in fixed { m[p.cell] = p.piece }
        return m
    }

    public var stationMap: [Cell: StationSpec] {
        var m: [Cell: StationSpec] = [:]
        for s in stations { m[s.cell] = s }
        return m
    }

    /// can the player put a piece here?
    public func placeable(_ c: Cell) -> Bool {
        inBounds(c) && terrainAt(c) == .floor && !fixed.contains { $0.x == c.x && $0.y == c.y }
            && !stations.contains { $0.x == c.x && $0.y == c.y }
    }

    public func inventoryCount(_ t: PieceType) -> Int { inventory[t.rawValue] ?? 0 }

    public var totalPieces: Int { inventory.values.reduce(0, +) }

    public var solutionMap: [Cell: Piece] {
        var m: [Cell: Piece] = [:]
        for p in solution { m[p.cell] = p.piece }
        return m
    }
}
