import SpriteKit
import HoardCore

/// The puzzle board: floor, belts, stations and the items riding them.
/// Uses Gemini sprites from SpriteBank where they exist and clean fallback shapes elsewhere.
@MainActor
final class BoardScene: SKScene, UIGestureRecognizerDelegate {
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
    private let slotLayer = SKNode()
    private let cam = SKCameraNode()
    private var camBase = CGPoint.zero
    private var combo = 0
    /// pinch zoom + two-finger pan only on big boards
    var zoomEnabled: Bool { level.w * level.h >= 70 }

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
        slotLayer.zPosition = 5
        addChild(slotLayer)
        buildFloor()
        buildStations()
        camBase = CGPoint(x: size.width / 2, y: size.height / 2)
        cam.position = camBase
        addChild(cam)
        camera = cam
    }

    /// soft round light, white, tinted per use (additive)
    static let glowTexture: SKTexture = {
        let r: CGFloat = 64
        let img = UIGraphicsImageRenderer(size: CGSize(width: r * 2, height: r * 2)).image { ctx in
            let colors = [UIColor.white.cgColor, UIColor.white.withAlphaComponent(0.35).cgColor, UIColor.white.withAlphaComponent(0).cgColor] as CFArray
            let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 0.35, 1])!
            ctx.cgContext.drawRadialGradient(grad, startCenter: CGPoint(x: r, y: r), startRadius: 0, endCenter: CGPoint(x: r, y: r), endRadius: r, options: [])
        }
        return SKTexture(image: img)
    }()

    static func glow(_ color: UIColor, size: CGFloat, alpha: CGFloat = 1) -> SKSpriteNode {
        let g = SKSpriteNode(texture: glowTexture, size: CGSize(width: size, height: size))
        g.color = color
        g.colorBlendFactor = 1
        g.blendMode = .add
        g.alpha = alpha
        return g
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
        // one soft shadow under the whole board and a warm light pool in the middle: the cave picture behind shows through
        let shade = SKShapeNode(rect: CGRect(x: -6, y: -6, width: size.width + 12, height: size.height + 12), cornerRadius: 28)
        shade.fillColor = UIColor(red: 0.05, green: 0.03, blue: 0.02, alpha: 0.30)
        shade.strokeColor = UIColor(red: 1, green: 0.8, blue: 0.45, alpha: 0.18)
        shade.lineWidth = 3
        floorLayer.addChild(shade)
        let pool = Self.glow(UIColor(red: 1, green: 0.72, blue: 0.35, alpha: 1), size: max(size.width, size.height) * 1.2, alpha: 0.22)
        pool.position = CGPoint(x: size.width / 2, y: size.height / 2)
        floorLayer.addChild(pool)
        pool.run(.repeatForever(.sequence([.fadeAlpha(to: 0.28, duration: 2.2), .fadeAlpha(to: 0.20, duration: 2.2)])))
        for y in 0..<level.h {
            for x in 0..<level.w {
                let c = Cell(x, y)
                let t = level.terrainAt(c)
                if t != .floor, let node = floorSprite(c) {
                    floorLayer.addChild(node)
                    continue
                }
                if t == .floor && level.placeable(c) {
                    let slot = SKShapeNode(rect: CGRect(x: -s / 2 + 9, y: -s / 2 + 9, width: s - 18, height: s - 18), cornerRadius: 16)
                    slot.fillColor = UIColor(white: 0, alpha: 0.10)
                    slot.strokeColor = UIColor(red: 1, green: 0.88, blue: 0.6, alpha: 0.22)
                    slot.lineWidth = 2.5
                    slot.position = point(c)
                    slotLayer.addChild(slot)
                }
            }
        }
    }

    /// build slots are only shown while the player builds
    func setBuilding(_ on: Bool) {
        slotLayer.run(.fadeAlpha(to: on ? 1 : 0, duration: 0.3))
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
        if st.kind == .hoard, let tex = SpriteBank.shared.texture("dragon_1_master", group: "dragon") {
            let light = Self.glow(Palette.gold, size: s * 2.4, alpha: 0.35)
            light.name = "light"
            root.addChild(light)
            let sp = SKSpriteNode(texture: tex)
            sp.size = CGSize(width: s * 1.75, height: s * 1.75)
            sp.anchorPoint = CGPoint(x: 0.5, y: 0.2)
            sp.position = CGPoint(x: 0, y: -s * 0.25)
            sp.name = "body"
            sp.run(.repeatForever(.sequence([.scaleX(to: 1.02, y: 1.035, duration: 1.6), .scaleX(to: 1, y: 1, duration: 1.6)])))
            root.addChild(sp)
            root.zPosition = 3
            root.run(.repeatForever(.sequence([.wait(forDuration: 1.1), .run { [weak root] in
                guard let root else { return }
                let z = SKLabelNode(fontNamed: "RubikBlack-Regular")
                z.text = "z"; z.fontSize = 34; z.fontColor = UIColor(red: 0.85, green: 0.93, blue: 1, alpha: 1)
                z.position = CGPoint(x: s * 0.45, y: s * 0.55)
                root.addChild(z)
                z.run(.sequence([.group([.moveBy(x: 24, y: 50, duration: 1.4), .scale(to: 1.6, duration: 1.4), .fadeOut(withDuration: 1.4)]), .removeFromParent()]))
            }])))
        } else if let tex = SpriteBank.shared.texture(StationArt.name(st.kind.rawValue), group: "stations") {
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
        if on && !beltsMoving { powerWave() }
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
            let root = SKNode()
            root.addChild(Self.glow(UIColor(red: 1, green: 0.78, blue: 0.35, alpha: 1), size: s * 1.1, alpha: 0.35))
            let sp = SKSpriteNode(texture: tex)
            sp.size = CGSize(width: s * 0.84, height: s * 0.84)
            sp.run(.repeatForever(.sequence([.moveBy(x: 0, y: 3, duration: 0.18), .moveBy(x: 0, y: -3, duration: 0.18)])))
            root.addChild(sp)
            return root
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
                node.run(.group([.move(to: target, duration: duration),
                                 .sequence([.scale(to: 1.3, duration: duration * 0.45), .scale(to: 1, duration: duration * 0.35)])]))
                itemLayer.addChild(node)
                addTrail(to: node)
                itemNodes[it.id] = node
            }
            lastItemCells[it.id] = it.cell
        }
        // effects
        for e in events {
            switch e.kind {
            case .deliver: delivered(at: e.cell, delay: duration)
            case .junk, .spill, .burn, .jam:
                burst(at: point(e.cell), color: Palette.danger, count: 6)
                shake()
            case .emit:
                stationNodes[e.cell]?.run(.sequence([.scale(to: 1.08, duration: 0.06), .scale(to: 1, duration: 0.10)]))
            case .portal: burst(at: point(e.cell), color: .cyan, count: 6)
            }
        }
        // working stations: furnace glows, anvil rings and sparks
        for (c, st) in sim.stations {
            guard let node = stationNodes[c], let spec = level.stationMap[c] else { continue }
            working(node, kind: spec.kind, busy: st.busy != nil, at: point(c))
        }
    }

    func clearItems() {
        combo = 0
        for (_, n) in stationNodes { n.childNode(withName: "heat")?.removeFromParent() }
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

    func shake(_ amount: CGFloat = 8) {
        var steps: [SKAction] = []
        for i in 0..<6 {
            let dx: CGFloat = i % 2 == 0 ? amount : -amount
            let dy: CGFloat = i % 3 == 0 ? amount * 0.5 : -amount * 0.5
            steps.append(SKAction.moveBy(x: dx, y: dy, duration: 0.03))
        }
        steps.append(SKAction.move(to: camBase, duration: 0.04))
        let a = SKAction.sequence(steps)
        cam.run(a, withKey: "shake")
    }

    // MARK: juice

    private func addTrail(to node: SKNode) {
        let e = SKEmitterNode()
        e.particleTexture = Self.glowTexture
        e.particleBirthRate = 26
        e.particleLifetime = 0.35
        e.particleSize = CGSize(width: 26, height: 26)
        e.particleScaleSpeed = -2
        e.particleAlpha = 0.45
        e.particleAlphaSpeed = -1.3
        e.particleColor = UIColor(red: 1, green: 0.82, blue: 0.35, alpha: 1)
        e.particleColorBlendFactor = 1
        e.particleBlendMode = .add
        e.particlePositionRange = CGVector(dx: 12, dy: 12)
        e.zPosition = -1
        e.targetNode = itemLayer
        node.addChild(e)
    }

    /// a treasure reaches the hoard: coins fly, the dragon purrs, the camera punches, combo grows
    private func delivered(at c: Cell, delay: TimeInterval) {
        let p = point(c)
        combo += 1
        let k = combo
        run(.sequence([.wait(forDuration: delay * 0.8), .run { [weak self] in
            guard let self else { return }
            self.coinBurst(at: p, count: 10 + min(k, 6) * 2)
            self.burst(at: p, color: Palette.gold, count: 12)
            if let n = self.stationNodes[c] {
                n.run(.sequence([.group([.scaleX(to: 1.12, y: 0.92, duration: 0.07), .moveBy(x: 0, y: 10, duration: 0.07)]),
                                 .group([.scaleX(to: 0.96, y: 1.08, duration: 0.10), .moveBy(x: 0, y: -10, duration: 0.10)]),
                                 .scale(to: 1, duration: 0.1)]))
                if let light = n.childNode(withName: "light") {
                    light.run(.sequence([.fadeAlpha(to: 0.9, duration: 0.06), .fadeAlpha(to: 0.35, duration: 0.5)]))
                }
            }
            let label = SKLabelNode(fontNamed: "RubikBlack-Regular")
            label.text = k == 1 ? "+1" : (Locale.preferredLanguages.first?.hasPrefix("ru") ?? false ? "КОМБО x\(k)!" : "COMBO x\(k)!")
            label.fontSize = k == 1 ? 46 : 50 + CGFloat(min(k, 6)) * 4
            label.fontColor = [UIColor(red: 1, green: 0.89, blue: 0.48, alpha: 1), UIColor(red: 1, green: 0.69, blue: 0.23, alpha: 1),
                               UIColor(red: 1, green: 0.48, blue: 0.23, alpha: 1)][min(k - 1, 2)]
            label.position = CGPoint(x: min(max(p.x, 160), self.size.width - 160), y: p.y + Self.cell * 0.9)
            label.zPosition = 50
            label.setScale(0.3)
            let shadow = label.copy() as! SKLabelNode
            shadow.fontColor = UIColor(red: 0.16, green: 0.08, blue: 0.03, alpha: 1)
            shadow.position = CGPoint(x: 0, y: -4); shadow.zPosition = -1; shadow.setScale(1)
            label.addChild(shadow)
            self.fxLayer.addChild(label)
            label.run(.sequence([.scale(to: 1.15, duration: 0.12), .scale(to: 1, duration: 0.08),
                                 .group([.moveBy(x: 0, y: 70, duration: 0.8), .sequence([.wait(forDuration: 0.4), .fadeOut(withDuration: 0.4)])]),
                                 .removeFromParent()]))
            self.punch(CGFloat(0.035) * CGFloat(min(k, 4)))
            self.shake(CGFloat(3 + min(k, 4) * 2))
        }]))
    }

    private func coinBurst(at p: CGPoint, count: Int) {
        guard let tex = SpriteBank.shared.texture("coin_gold") else { return }
        for _ in 0..<count {
            let c = SKSpriteNode(texture: tex, size: CGSize(width: 34, height: 34))
            c.position = p
            c.zPosition = 40
            fxLayer.addChild(c)
            let dx = CGFloat.random(in: -150...150), up = CGFloat.random(in: 110...230)
            let path = CGMutablePath()
            path.move(to: p)
            path.addQuadCurve(to: CGPoint(x: p.x + dx, y: p.y - 40), control: CGPoint(x: p.x + dx * 0.5, y: p.y + up * 1.6))
            let fly = SKAction.follow(path, asOffset: false, orientToPath: false, duration: 0.7)
            let spin = SKAction.rotate(byAngle: CGFloat.random(in: -6...6), duration: 0.7)
            let fade = SKAction.sequence([SKAction.wait(forDuration: 0.45), SKAction.fadeOut(withDuration: 0.25)])
            c.run(SKAction.sequence([SKAction.group([fly, spin, fade]), SKAction.removeFromParent()]))
        }
    }

    /// quick camera zoom-in and back
    private func punch(_ amount: CGFloat) {
        let base = cam.xScale
        cam.run(.sequence([.scale(to: base * (1 - amount), duration: 0.08), .scale(to: base, duration: 0.25)]), withKey: "punch")
    }

    private func working(_ node: SKNode, kind: StationKind, busy: Bool, at p: CGPoint) {
        switch kind {
        case .furnace, .mixer:
            if busy && node.childNode(withName: "heat") == nil {
                let h = Self.glow(UIColor(red: 1, green: 0.45, blue: 0.1, alpha: 1), size: Self.cell * 2.2, alpha: 0)
                h.name = "heat"
                h.zPosition = -1
                node.addChild(h)
                h.run(.repeatForever(.sequence([.fadeAlpha(to: 0.85, duration: 0.25), .fadeAlpha(to: 0.55, duration: 0.25)])))
                node.run(.sequence([.scale(to: 1.08, duration: 0.1), .scale(to: 1, duration: 0.15)]))
            } else if !busy, let h = node.childNode(withName: "heat") {
                h.name = nil
                h.run(.sequence([.fadeOut(withDuration: 0.3), .removeFromParent()]))
            }
        case .anvil, .jeweler, .coinpress, .polisher:
            guard busy else { return }
            node.run(.sequence([.scaleX(to: 1.06, y: 0.94, duration: 0.05), .scale(to: 1, duration: 0.1)]))
            let ring = SKShapeNode(ellipseOf: CGSize(width: Self.cell * 0.6, height: Self.cell * 0.25))
            ring.strokeColor = UIColor(red: 1, green: 0.86, blue: 0.55, alpha: 0.9)
            ring.lineWidth = 5
            ring.position = CGPoint(x: p.x, y: p.y + 6)
            fxLayer.addChild(ring)
            ring.run(.sequence([.group([.scale(to: 2.2, duration: 0.3), .fadeOut(withDuration: 0.3)]), .removeFromParent()]))
            burst(at: CGPoint(x: p.x, y: p.y + 20), color: UIColor(red: 1, green: 0.75, blue: 0.25, alpha: 1), count: 7)
        default: break
        }
    }

    /// level won: gold rain over the board (the result card comes a moment later)
    func celebrate() {
        guard let tex = SpriteBank.shared.texture("coin_gold") else { return }
        for i in 0..<36 {
            let c = SKSpriteNode(texture: tex, size: CGSize(width: CGFloat.random(in: 26...44), height: 0))
            c.size.height = c.size.width
            c.position = CGPoint(x: .random(in: 0...size.width), y: size.height + 60)
            c.zPosition = 60
            fxLayer.addChild(c)
            let fallX = CGFloat.random(in: -40...40)
            let fallY: CGFloat = -size.height - 140
            let fallT = TimeInterval.random(in: 0.8...1.3)
            let spin = CGFloat.random(in: -8...8)
            let fall = SKAction.group([SKAction.moveBy(x: fallX, y: fallY, duration: fallT),
                                       SKAction.rotate(byAngle: spin, duration: 1.2)])
            c.run(SKAction.sequence([SKAction.wait(forDuration: Double(i) * 0.025), fall, SKAction.removeFromParent()]))
        }
        let flash = Self.glow(.white, size: max(size.width, size.height) * 1.6, alpha: 0)
        flash.position = CGPoint(x: size.width / 2, y: size.height / 2)
        flash.zPosition = 59
        fxLayer.addChild(flash)
        flash.run(.sequence([.fadeAlpha(to: 0.45, duration: 0.12), .fadeOut(withDuration: 0.5), .removeFromParent()]))
        shake(10)
    }

    /// Start: a wave of light runs from the sources along the belts
    private func powerWave() {
        let sources = level.stations.filter { $0.kind == .source }.map(\.cell)
        for (c, v) in pieceNodes {
            let d = sources.map { abs($0.x - c.x) + abs($0.y - c.y) }.min() ?? 0
            let g = Self.glow(UIColor(red: 1, green: 0.9, blue: 0.55, alpha: 1), size: Self.cell * 1.4, alpha: 0)
            g.position = v.2.position
            g.zPosition = 1
            fxLayer.addChild(g)
            g.run(.sequence([.wait(forDuration: Double(d) * 0.06), .fadeAlpha(to: 0.8, duration: 0.08), .fadeOut(withDuration: 0.3), .removeFromParent()]))
        }
    }

    // MARK: zoom (big boards)

    override func didMove(to view: SKView) {
        guard zoomEnabled, view.gestureRecognizers?.isEmpty ?? true else { return }
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(onPinch(_:)))
        pinch.cancelsTouchesInView = false
        let pan = UIPanGestureRecognizer(target: self, action: #selector(onPan(_:)))
        pan.maximumNumberOfTouches = 2
        pan.cancelsTouchesInView = false
        pan.delegate = self
        pinch.delegate = self

        view.addGestureRecognizer(pinch)
        view.addGestureRecognizer(pan)
    }

    /// One finger drags the map, except when it starts on the player's own piece (that drags the piece).
    /// A tap still places pieces, so building never happens by accident while scrolling.
    func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
        guard let pan = g as? UIPanGestureRecognizer, pan.numberOfTouches < 2, let v = view else { return true }
        if cam.xScale > 0.99 { return false }       // nothing to scroll when the whole board is visible
        let p = convertPoint(fromView: pan.location(in: v))
        if let c = cell(at: p), let node = pieceNodes[c], !node.1 { return false }
        return true
    }

    func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith o: UIGestureRecognizer) -> Bool { true }

    @objc private func onPinch(_ g: UIPinchGestureRecognizer) {
        touchStart = nil
        let s = min(1, max(0.5, cam.xScale / g.scale))
        cam.setScale(s)
        g.scale = 1
        clampCamera()
    }

    @objc private func onPan(_ g: UIPanGestureRecognizer) {
        touchStart = nil
        guard let v = view else { return }
        let t = g.translation(in: v)
        let k = size.width / max(1, v.bounds.width) * cam.xScale
        camBase = CGPoint(x: camBase.x - t.x * k, y: camBase.y + t.y * k)
        g.setTranslation(.zero, in: v)
        clampCamera()
    }

    private func clampCamera() {
        let halfW = size.width * cam.xScale / 2, halfH = size.height * cam.yScale / 2
        camBase.x = min(max(camBase.x, halfW), size.width - halfW)
        camBase.y = min(max(camBase.y, halfH), size.height - halfH)
        cam.position = camBase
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
