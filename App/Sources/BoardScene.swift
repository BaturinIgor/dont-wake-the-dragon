import SpriteKit
import HoardCore

/// The puzzle board: floor, belts, stations and the items riding them.
/// Uses Gemini sprites from SpriteBank where they exist and clean fallback shapes elsewhere.
@MainActor
final class BoardScene: SKScene {
    static let cell: CGFloat = 100

    var onTap: ((Cell) -> Void)?
    var onLongPress: ((Cell) -> Void)?
    var onDrag: ((Cell, Cell) -> Void)?

    private(set) var level: Level
    private let floorLayer = SKNode()
    private let pieceLayer = SKNode()
    private let stationLayer = SKNode()
    private let itemLayer = SKNode()
    private let fxLayer = SKNode()
    private let previewLayer = SKNode()
    private var pieceNodes: [Cell: (Piece, Bool, SKNode, Int)] = [:]   // piece, fixed, node, shape (0 straight, 1 corner from right, -1 corner from left)
    private var stationNodes: [Cell: SKNode] = [:]
    private var itemNodes: [Int: SKNode] = [:]
    private var lastItemCells: [Int: Cell] = [:]
    private var beltsMoving = false

    init(level: Level) {
        self.level = level
        super.init(size: CGSize(width: CGFloat(level.w) * Self.cell, height: CGFloat(level.h) * Self.cell))
        scaleMode = .aspectFit
        backgroundColor = .clear
        anchorPoint = .zero
        for (i, l) in [floorLayer, pieceLayer, stationLayer, itemLayer, previewLayer, fxLayer].enumerated() {
            l.zPosition = CGFloat(i * 10)
            addChild(l)
        }
        buildFloor()
        buildStations()
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    // MARK: geometry

    func point(_ c: Cell) -> CGPoint {
        CGPoint(x: (CGFloat(c.x) + 0.5) * Self.cell, y: (CGFloat(level.h - 1 - c.y) + 0.5) * Self.cell)
    }

    func cell(at p: CGPoint) -> Cell? {
        let c = Cell(Int(p.x / Self.cell), level.h - 1 - Int(p.y / Self.cell))
        return level.inBounds(c) && p.x >= 0 && p.y >= 0 ? c : nil
    }

    private static func angle(_ d: Dir) -> CGFloat {
        // sprites and arrows are drawn pointing UP
        switch d {
        case .up: return 0
        case .right: return -.pi / 2
        case .down: return .pi
        case .left: return .pi / 2
        }
    }

    // MARK: static board

    private func buildFloor() {
        let s = Self.cell
        let frame = SKShapeNode(rect: CGRect(x: -8, y: -8, width: size.width + 16, height: size.height + 16), cornerRadius: 22)
        frame.fillColor = Palette.caveDark
        frame.strokeColor = UIColor(white: 0, alpha: 0.6)
        frame.lineWidth = 6
        floorLayer.addChild(frame)
        for y in 0..<level.h {
            for x in 0..<level.w {
                let c = Cell(x, y)
                if let node = floorSprite(c) {
                    floorLayer.addChild(node)
                    continue
                }
                let t = level.terrainAt(c)
                let tile = SKShapeNode(rect: CGRect(x: -s / 2 + 2, y: -s / 2 + 2, width: s - 4, height: s - 4), cornerRadius: 10)
                tile.position = point(c)
                tile.lineWidth = 0
                switch t {
                case .floor:
                    tile.fillColor = (x + y) % 2 == 0 ? Palette.floorA : Palette.floorB
                case .rock:
                    tile.fillColor = Palette.floorB
                    let rock = SKShapeNode(ellipseOf: CGSize(width: s * 0.78, height: s * 0.62))
                    rock.fillColor = Palette.rock
                    rock.strokeColor = UIColor(white: 0.15, alpha: 1)
                    rock.lineWidth = 4
                    tile.addChild(rock)
                case .lava:
                    tile.fillColor = Palette.lava
                    tile.glowWidth = 6
                    tile.strokeColor = UIColor(red: 1, green: 0.85, blue: 0.3, alpha: 0.8)
                    tile.lineWidth = 3
                    tile.run(.repeatForever(.sequence([.fadeAlpha(to: 0.75, duration: 0.9), .fadeAlpha(to: 1, duration: 0.9)])))
                }
                floorLayer.addChild(tile)
            }
        }
    }

    /// Gemini floor tiles: stone varies per cell (stable hash), lava pulses, rock = stone + rock pile on top.
    private func floorSprite(_ c: Cell) -> SKNode? {
        let s = Self.cell
        let h = (c.x &* 73_856_093 ^ c.y &* 19_349_663 ^ level.id &* 83_492_791) & 0x7fff_ffff
        let bank = SpriteBank.shared
        let t = level.terrainAt(c)
        let name: String
        switch t {
        case .lava: name = "floor_lava_\(h % 2 + 1)"
        default:
            // mostly plain stone, a few gold-dust / moss / crack accents so the cave doesn't look tiled
            switch h % 23 {
            case 0: name = "floor_gold_\(h / 23 % 2 + 1)"
            case 1: name = "floor_moss_\(h / 23 % 2 + 1)"
            case 2: name = "floor_crack_\(h / 23 % 2 + 1)"
            default: name = "floor_stone_\(h % 4 + 1)"
            }
        }
        guard let tex = bank.texture(name, group: "floor") else { return nil }
        let tile = SKSpriteNode(texture: tex, size: CGSize(width: s + 1, height: s + 1))
        tile.position = point(c)
        tile.zRotation = t == .lava ? 0 : CGFloat(h / 7 % 4) * .pi / 2
        if t == .lava {
            tile.run(.repeatForever(.sequence([.colorize(with: .white, colorBlendFactor: 0.18, duration: 0.9),
                                               .colorize(withColorBlendFactor: 0, duration: 0.9)])))
        }
        if t == .rock, let rt = bank.texture("rock_pile", group: "decor") {
            let rock = SKSpriteNode(texture: rt, size: CGSize(width: s * 0.92, height: s * 0.92))
            tile.addChild(rock)
            tile.zRotation = 0
        }
        return tile
    }

    private func buildStations() {
        for st in level.stations {
            let n = stationNode(st)
            n.position = point(st.cell)
            stationLayer.addChild(n)
            stationNodes[st.cell] = n
        }
    }

    private func stationNode(_ st: StationSpec) -> SKNode {
        let s = Self.cell
        let root = SKNode()
        if let tex = SpriteBank.shared.texture(StationArt.name(st.kind.rawValue), group: "stations") {
            let sp = SKSpriteNode(texture: tex)
            sp.size = CGSize(width: s * 1.15, height: s * 1.15)
            sp.name = "body"
            root.addChild(sp)
        } else {
            let body = SKShapeNode(rect: CGRect(x: -s * 0.44, y: -s * 0.44, width: s * 0.88, height: s * 0.88), cornerRadius: 18)
            body.fillColor = Palette.station(st.kind.rawValue)
            body.strokeColor = UIColor(white: 0, alpha: 0.55)
            body.lineWidth = 5
            body.name = "body"
            root.addChild(body)
            // what it makes: show the product (or the hoard's coin) as an icon
            if let icon = stationIcon(st) {
                icon.setScale(0.62)
                root.addChild(icon)
            }
        }
        // output notch
        if st.kind != .hoard && st.kind != .chest && st.kind != .portal {
            let tri = SKShapeNode(path: Self.chevronPath(width: s * 0.26, height: s * 0.12))
            tri.fillColor = Palette.arrow
            tri.strokeColor = .clear
            tri.position = CGPoint(x: 0, y: s * 0.40)
            let holder = SKNode()
            holder.zRotation = Self.angle(st.outDir)
            holder.addChild(tri)
            root.addChild(holder)
        }
        let glow = SKShapeNode(circleOfRadius: s * 0.46)
        glow.fillColor = .clear
        glow.strokeColor = Palette.gold
        glow.lineWidth = 6
        glow.glowWidth = 8
        glow.alpha = 0
        glow.name = "glow"
        root.addChild(glow)
        return root
    }

    private func stationIcon(_ st: StationSpec) -> SKNode? {
        let item: String?
        switch st.kind {
        case .source: item = st.emit?.first
        case .hoard, .chest: item = st.wants?.first ?? level.orders.keys.sorted().first
        default: item = st.recipes?.first?.output
        }
        return item.map { itemNode($0) }
    }

    // MARK: pieces

    static func chevronPath(width: CGFloat, height: CGFloat) -> CGPath {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: -width / 2, y: -height / 2))
        p.addLine(to: CGPoint(x: 0, y: height / 2))
        p.addLine(to: CGPoint(x: width / 2, y: -height / 2))
        p.addLine(to: CGPoint(x: width / 4, y: -height / 2))
        p.addLine(to: CGPoint(x: 0, y: 0))
        p.addLine(to: CGPoint(x: -width / 4, y: -height / 2))
        p.closeSubpath()
        return p
    }

    /// Does whatever stands at `from` push items into `to`?
    private func feeds(_ from: Cell, into to: Cell, pieces: [Cell: (Piece, Bool)], stations: [Cell: StationSpec]) -> Bool {
        if let (p, _) = pieces[from] {
            switch p.type {
            case .belt: return from.moved(p.dir) == to
            case .splitter: return from.moved(p.dir.turnedLeft) == to || from.moved(p.dir.turnedRight) == to
            case .bridge: return true
            }
        }
        if let st = stations[from], st.kind != .hoard, st.kind != .chest, st.kind != .portal { return from.moved(st.outDir) == to }
        return false
    }

    /// A belt fed only from one side is drawn as a curve, so the turn is visible.
    private func beltShape(_ c: Cell, _ p: Piece, pieces: [Cell: (Piece, Bool)], stations: [Cell: StationSpec]) -> Int {
        guard p.type == .belt else { return 0 }
        if feeds(c.moved(p.dir.opposite), into: c, pieces: pieces, stations: stations) { return 0 }
        let r = feeds(c.moved(p.dir.turnedRight), into: c, pieces: pieces, stations: stations)
        let l = feeds(c.moved(p.dir.turnedLeft), into: c, pieces: pieces, stations: stations)
        if r && !l { return 1 }
        if l && !r { return -1 }
        return 0
    }

    private func pieceNode(_ piece: Piece, fixed: Bool, shape: Int = 0) -> SKNode {
        let s = Self.cell
        let root = SKNode()
        let spriteName: String
        switch piece.type {
        case .belt: spriteName = shape == 0 ? "belt_straight" : "belt_corner"
        case .splitter: spriteName = "belt_splitter"
        case .bridge: spriteName = "belt_bridge"
        }
        let holder = SKNode()
        holder.zRotation = Self.angle(piece.dir)
        root.addChild(holder)
        if let tex = SpriteBank.shared.texture(spriteName, group: "belts") {
            let sp = SKSpriteNode(texture: tex)
            sp.size = CGSize(width: s + 2, height: s + 2)
            // fixed belts are a touch darker so the player's own pieces stand out
            if fixed { sp.color = .black; sp.colorBlendFactor = 0.22 }
            if shape != 0 {
                // the corner art enters from the bottom and leaves right: turn it so it leaves up (= piece dir)
                sp.zRotation = .pi / 2
                let mirror = SKNode()
                mirror.xScale = shape < 0 ? -1 : 1
                mirror.addChild(sp)
                holder.addChild(mirror)
            } else {
                holder.addChild(sp)
            }
        } else {
            let base = SKShapeNode(rect: CGRect(x: -s * 0.40, y: -s * 0.48, width: s * 0.80, height: s * 0.96), cornerRadius: 12)
            base.fillColor = fixed ? Palette.beltFixed : Palette.beltPlaced
            base.strokeColor = fixed ? Palette.rail.withAlphaComponent(0.7) : Palette.arrow.withAlphaComponent(0.9)
            base.lineWidth = fixed ? 4 : 5
            holder.addChild(base)
            if piece.type == .bridge {
                let cross = SKShapeNode(rect: CGRect(x: -s * 0.48, y: -s * 0.30, width: s * 0.96, height: s * 0.60), cornerRadius: 10)
                cross.fillColor = Palette.rail.withAlphaComponent(0.5)
                cross.strokeColor = .clear
                holder.addChild(cross)
            }
        }
        // moving chevrons show the direction
        let arrows = SKNode()
        arrows.name = "arrows"
        let dirs: [CGFloat] = shape != 0 ? [] : piece.type == .splitter ? [.pi / 2, -.pi / 2] : [0]
        for a in dirs {
            let lane = SKNode()
            lane.zRotation = a
            for k in 0..<2 {
                let ch = SKShapeNode(path: Self.chevronPath(width: s * 0.36, height: s * 0.16))
                ch.fillColor = Palette.arrow.withAlphaComponent(fixed ? 0.55 : 0.95)
                ch.strokeColor = .clear
                ch.position = CGPoint(x: 0, y: CGFloat(k) * s * 0.34 - s * 0.12)
                lane.addChild(ch)
            }
            arrows.addChild(lane)
        }
        holder.addChild(arrows)
        if !fixed {
            root.setScale(0.6)
            root.run(.sequence([.scale(to: 1.08, duration: 0.10), .scale(to: 1.0, duration: 0.08)]))
        }
        return root
    }

    /// draws fixed and placed pieces; only changed cells are rebuilt
    func sync(placed: [Cell: Piece]) {
        var want: [Cell: (Piece, Bool)] = [:]
        for p in level.fixed { want[p.cell] = (p.piece, true) }
        for (c, p) in placed { want[c] = (p, false) }
        let stations = level.stationMap
        var shapes: [Cell: Int] = [:]
        for (c, w) in want { shapes[c] = beltShape(c, w.0, pieces: want, stations: stations) }
        for (c, old) in pieceNodes where want[c] == nil || want[c]!.0 != old.0 || want[c]!.1 != old.1 || shapes[c] != old.3 {
            old.2.removeFromParent()
            pieceNodes[c] = nil
        }
        for (c, w) in want where pieceNodes[c] == nil {
            let n = pieceNode(w.0, fixed: w.1, shape: shapes[c] ?? 0)
            n.position = point(c)
            pieceLayer.addChild(n)
            pieceNodes[c] = (w.0, w.1, n, shapes[c] ?? 0)
        }
        setBeltsMoving(beltsMoving)
    }

    func setBeltsMoving(_ on: Bool, tick: TimeInterval = 0.3) {
        beltsMoving = on
        for (_, v) in pieceNodes {
            guard let arrows = v.2.childNode(withName: "//arrows") else { continue }
            arrows.removeAllActions()
            arrows.position = .zero
            if on {
                let step = Self.cell * 0.34
                arrows.run(.repeatForever(.sequence([.moveBy(x: 0, y: step, duration: tick), .moveBy(x: 0, y: -step, duration: 0)])))
            }
        }
    }

    // MARK: items

    func itemNode(_ id: String) -> SKNode {
        let s = Self.cell
        if let tex = SpriteBank.shared.texture(id) {
            let sp = SKSpriteNode(texture: tex)
            sp.size = CGSize(width: s * 0.66, height: s * 0.66)
            return sp
        }
        let c = SKShapeNode(circleOfRadius: s * 0.22)
        c.fillColor = Palette.item(id)
        c.strokeColor = UIColor(white: 0, alpha: 0.6)
        c.lineWidth = 4
        return c
    }

    /// animate one simulation tick: items glide, new ones pop out, delivered ones fly in, lost ones fall
    func apply(_ sim: Simulation, events: [SimEvent], duration: TimeInterval) {
        let now = Dictionary(uniqueKeysWithValues: sim.items.map { ($0.id, $0) })
        // gone items
        for (id, node) in itemNodes where now[id] == nil {
            let from = lastItemCells[id]
            let ev = events.first { e in
                guard let f = from else { return false }
                return abs(e.cell.x - f.x) + abs(e.cell.y - f.y) <= 1 && e.kind != .emit
            }
            itemNodes[id] = nil
            lastItemCells[id] = nil
            if let ev = ev {
                switch ev.kind {
                case .deliver, .portal:
                    node.run(.sequence([.group([.move(to: point(ev.cell), duration: duration), .scale(to: 0.3, duration: duration)]),
                                        .removeFromParent()]))
                case .burn:
                    node.run(.sequence([.move(to: point(ev.cell), duration: duration * 0.6),
                                        .group([.colorize(with: .orange, colorBlendFactor: 1, duration: 0.2), .fadeOut(withDuration: 0.3)]),
                                        .removeFromParent()]))
                default:
                    let dx = CGFloat(ev.cell.x - (from?.x ?? ev.cell.x)) * Self.cell * 0.6
                    let dy = -CGFloat(ev.cell.y - (from?.y ?? ev.cell.y)) * Self.cell * 0.6
                    node.run(.sequence([.group([.moveBy(x: dx, y: dy - 30, duration: 0.35), .rotate(byAngle: 2.5, duration: 0.35),
                                                .fadeOut(withDuration: 0.35)]), .removeFromParent()]))
                }
            } else {
                node.run(.sequence([.fadeOut(withDuration: 0.2), .removeFromParent()]))
            }
        }
        // moving / new items
        for it in sim.items {
            let target = point(it.cell)
            if let node = itemNodes[it.id] {
                node.run(.move(to: target, duration: duration), withKey: "move")
            } else {
                let node = itemNode(it.item)
                let back = it.cell.moved(it.dir.opposite)
                node.position = level.inBounds(back) ? point(back) : target
                node.setScale(0.2)
                node.run(.group([.move(to: target, duration: duration), .scale(to: 1, duration: duration * 0.7)]))
                itemLayer.addChild(node)
                itemNodes[it.id] = node
            }
            lastItemCells[it.id] = it.cell
        }
        // effects
        for e in events {
            switch e.kind {
            case .deliver: burst(at: point(e.cell), color: Palette.gold, count: 10)
                stationNodes[e.cell]?.run(.sequence([.scale(to: 1.15, duration: 0.08), .scale(to: 1, duration: 0.12)]))
            case .junk, .spill, .burn, .jam:
                burst(at: point(e.cell), color: Palette.danger, count: 6)
                shake()
            case .emit:
                stationNodes[e.cell]?.run(.sequence([.scale(to: 1.08, duration: 0.06), .scale(to: 1, duration: 0.10)]))
            case .portal: burst(at: point(e.cell), color: .cyan, count: 6)
            }
        }
        // working stations glow
        for (c, st) in sim.stations {
            let glow = stationNodes[c]?.childNode(withName: "glow")
            glow?.alpha = st.busy != nil ? 0.9 : 0
        }
    }

    func clearItems() {
        itemLayer.removeAllChildren()
        itemNodes = [:]
        lastItemCells = [:]
        for (_, n) in stationNodes { n.childNode(withName: "glow")?.alpha = 0 }
    }

    private func burst(at p: CGPoint, color: UIColor, count: Int) {
        for i in 0..<count {
            let spark = SKShapeNode(circleOfRadius: CGFloat.random(in: 4...8))
            spark.fillColor = color
            spark.strokeColor = .clear
            spark.position = p
            spark.glowWidth = 3
            fxLayer.addChild(spark)
            let a = CGFloat(i) / CGFloat(count) * .pi * 2 + .random(in: -0.3...0.3)
            let r = CGFloat.random(in: 35...70)
            spark.run(.sequence([.group([.moveBy(x: cos(a) * r, y: sin(a) * r, duration: 0.35), .fadeOut(withDuration: 0.4),
                                         .scale(to: 0.3, duration: 0.4)]), .removeFromParent()]))
        }
    }

    func shake() {
        let a = SKAction.sequence((0..<6).map { i -> SKAction in SKAction.moveBy(x: i % 2 == 0 ? 8 : -8, y: 0, duration: 0.03) })
        for l in [floorLayer, pieceLayer, stationLayer, itemLayer] { l.run(a) }
    }

    // MARK: preview & hint

    func showPreview(_ cells: [Cell]) {
        previewLayer.removeAllChildren()
        for (i, c) in cells.enumerated() {
            let dot = SKShapeNode(circleOfRadius: 7)
            dot.fillColor = Palette.arrow.withAlphaComponent(0.8)
            dot.strokeColor = .clear
            dot.position = point(c)
            dot.alpha = 0
            dot.run(.sequence([.wait(forDuration: Double(i) * 0.03), .fadeIn(withDuration: 0.1)]))
            previewLayer.addChild(dot)
        }
    }

    func showHint(_ c: Cell, _ p: Piece) {
        let ghost = pieceNode(p, fixed: false)
        ghost.alpha = 0.55
        ghost.position = point(c)
        ghost.run(.sequence([.repeat(.sequence([.fadeAlpha(to: 0.2, duration: 0.4), .fadeAlpha(to: 0.7, duration: 0.4)]), count: 4),
                             .removeFromParent()]))
        fxLayer.addChild(ghost)
    }

    /// tutorial: a steady pulsing ghost + gold ring on the cell to tap next (nil hides it)
    func showGuide(_ g: (Cell, Piece)?) {
        fxLayer.childNode(withName: "guide")?.removeFromParent()
        guard let (c, p) = g else { return }
        let s = Self.cell
        let root = SKNode()
        root.name = "guide"
        root.position = point(c)
        let ghost = pieceNode(p, fixed: false)
        ghost.removeAllActions(); ghost.setScale(1); ghost.alpha = 0.45
        root.addChild(ghost)
        let ring = SKShapeNode(rect: CGRect(x: -s / 2 + 3, y: -s / 2 + 3, width: s - 6, height: s - 6), cornerRadius: 14)
        ring.strokeColor = Palette.gold
        ring.lineWidth = 7
        ring.glowWidth = 6
        root.addChild(ring)
        root.run(.repeatForever(.sequence([.group([.scale(to: 1.08, duration: 0.45), .fadeAlpha(to: 0.6, duration: 0.45)]),
                                           .group([.scale(to: 1.0, duration: 0.45), .fadeAlpha(to: 1, duration: 0.45)])])))
        fxLayer.addChild(root)
    }

    func flashCell(_ c: Cell, color: UIColor) {
        let s = Self.cell
        let r = SKShapeNode(rect: CGRect(x: -s / 2 + 4, y: -s / 2 + 4, width: s - 8, height: s - 8), cornerRadius: 12)
        r.strokeColor = color
        r.lineWidth = 6
        r.position = point(c)
        r.run(.sequence([.fadeOut(withDuration: 0.4), .removeFromParent()]))
        fxLayer.addChild(r)
    }

    // MARK: touches

    private var touchStart: (Cell, TimeInterval)?
    private var dragGhost: SKNode?

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, let c = cell(at: t.location(in: self)) else { return }
        touchStart = (c, t.timestamp)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, let start = touchStart, let node = pieceNodes[start.0], !node.1 else { return }
        let p = t.location(in: self)
        if dragGhost == nil, let c = cell(at: p), c != start.0 {
            let g = pieceNode(node.0, fixed: false)
            g.alpha = 0.7
            fxLayer.addChild(g)
            dragGhost = g
            node.2.alpha = 0.3
        }
        dragGhost?.position = p
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        defer { touchStart = nil; dragGhost?.removeFromParent(); dragGhost = nil }
        guard let t = touches.first, let start = touchStart else { return }
        let end = cell(at: t.location(in: self))
        if dragGhost != nil {
            pieceNodes[start.0]?.2.alpha = 1
            if let e = end, e != start.0 { onDrag?(start.0, e) } else if end == nil { onLongPress?(start.0) }
            return
        }
        guard let e = end, e == start.0 else { return }
        if t.timestamp - start.1 > 0.45 { onLongPress?(e) } else { onTap?(e) }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let s = touchStart { pieceNodes[s.0]?.2.alpha = 1 }
        touchStart = nil
        dragGhost?.removeFromParent()
        dragGhost = nil
    }
}
