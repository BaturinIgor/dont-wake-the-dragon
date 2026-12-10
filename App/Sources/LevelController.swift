import Foundation
import SwiftUI
import HoardCore

/// Glue between the puzzle rules (PuzzleSession) and the board (BoardScene) + HUD (LevelView).
@MainActor
final class LevelController: ObservableObject {
    let number: Int
    let session: PuzzleSession
    let scene: BoardScene

    @Published var selected: PieceType = .belt
    @Published private(set) var phase: PuzzleSession.Phase = .building
    @Published private(set) var noise = 0
    @Published private(set) var delivered: [String: Int] = [:]
    @Published private(set) var revision = 0          // bumps when the board changes (HUD counters)
    @Published var fast = false
    @Published private(set) var hintsUsed = 0
    /// tutorial coach text key for the first levels (nil = no coach)
    @Published private(set) var guide: String?
    var tutorial: Bool { number <= 3 }

    private var runTask: Task<Void, Never>?

    var tickDuration: TimeInterval { fast ? 0.14 : 0.30 }

    init(level n: Int) {
        number = n
        let lv = LevelPack.level(n) ?? LevelPack.all[0]
        session = PuzzleSession(level: lv)
        scene = BoardScene(level: lv)
        scene.onTap = { [weak self] c in self?.tap(c) }
        scene.onLongPress = { [weak self] c in self?.pickUp(c) }
        scene.onDrag = { [weak self] a, b in self?.drag(a, b) }
        scene.sync(placed: [:])
        if let first = availableTypes.first { selected = first }
        updateGuide()
    }

    var level: Level { session.level }

    /// piece types this level uses (tray buttons)
    var availableTypes: [PieceType] {
        PieceType.allCases.filter { level.inventoryCount($0) > 0 || (session.available($0) > 0) }
    }

    func count(_ t: PieceType) -> Int { session.available(t) }

    // MARK: editing

    func tap(_ c: Cell) {
        guard phase == .building else { return }
        if session.placements[c] != nil {
            session.rotate(at: c)
            Haptics.shared.selection()
            Sound.shared.play(.rotate)
        } else if session.canPlace(selected, at: c) {
            session.place(selected, at: c, dir: session.suggestedDir(at: c))
            Haptics.shared.light()
            Sound.shared.play(.place, volume: 0.7)
            if session.available(selected) == 0, let other = availableTypes.first(where: { session.available($0) > 0 }) {
                selected = other
            }
        } else {
            scene.flashCell(c, color: Palette.danger)
            Haptics.shared.warning()
            Sound.shared.play(.wrong)
            return
        }
        boardChanged()
    }

    func pickUp(_ c: Cell) {
        guard phase == .building, session.remove(at: c) != nil else { return }
        Haptics.shared.medium()
        Sound.shared.play(.remove)
        boardChanged()
    }

    func drag(_ a: Cell, _ b: Cell) {
        guard phase == .building else { return }
        if session.move(from: a, to: b) { Haptics.shared.light() } else { scene.flashCell(b, color: Palette.danger) }
        boardChanged()
    }

    func undo() {
        if session.undo() { Haptics.shared.selection(); boardChanged() }
    }

    func clearBoard() {
        session.clear()
        boardChanged()
    }

    func hint() {
        guard phase == .building, let h = session.hint() else { return }
        if hintsUsed > 0 || level.id > 10 {
            guard GameStore.shared.useBooster("hint") else { Haptics.shared.warning(); return }
        }
        hintsUsed += 1
        scene.showHint(h.0, h.1)
        Haptics.shared.soft()
    }

    private func boardChanged() {
        scene.sync(placed: session.placements)
        // dashed path from every source shows where things will go
        var path: [Cell] = []
        for st in level.stations where st.kind == .source { path += session.previewPath(from: st.cell) }
        scene.showPreview(path)
        revision += 1
        updateGuide()
    }

    /// Levels 1–3 lead by the hand: the next solution cell glows with a ghost piece, the right piece is
    /// selected, the coach says what to do; once the board is right it points at Start.
    private func updateGuide() {
        guard tutorial, phase == .building else { scene.showGuide(nil); guide = nil; return }
        if let (c, p) = session.hint() {
            scene.showGuide((c, p))
            if session.placements[c] == nil {
                if session.available(p.type) > 0 { selected = p.type }
                guide = number == 1 && session.placements.isEmpty ? "tut.first" : "tut.place"
            } else if session.placements[c]?.type == p.type {
                guide = "tut.rotate"
            } else {
                guide = "tut.wrong"
            }
        } else {
            scene.showGuide(nil)
            guide = "tut.run"
        }
    }

    // MARK: running

    func run() {
        guard phase == .building else { return }
        session.start()
        phase = .running
        guide = nil
        scene.showGuide(nil)
        noise = 0
        delivered = [:]
        scene.showPreview([])
        scene.clearItems()
        scene.setBuilding(false)
        scene.setBeltsMoving(true, tick: tickDuration)
        Haptics.shared.medium()
        Sound.shared.play(.start)
        runTask = Task { [weak self] in
            while let self = self, self.session.phase == .running {
                let events = self.session.tick()
                guard let sim = self.session.sim else { break }
                self.scene.apply(sim, events: events, duration: self.tickDuration)
                self.noise = sim.noise
                self.delivered = sim.delivered
                if events.contains(where: { $0.kind.isNoise }) { Haptics.shared.warning() }
                if events.contains(where: { $0.kind == .deliver }) { Haptics.shared.light(); Sound.shared.play(.coin, volume: 0.8) }
                try? await Task.sleep(nanoseconds: UInt64(self.tickDuration * 1_000_000_000))
            }
            self?.finished()
        }
    }

    private func finished() {
        scene.setBeltsMoving(false)
        if case .won = session.phase {
            scene.celebrate()
            Sound.shared.play(.win)
            Task { [weak self] in
                try? await Task.sleep(nanoseconds: 900_000_000)
                guard let self, case .won = self.session.phase else { return }
                self.phase = self.session.phase
                if case .won(let stars) = self.phase { GameStore.shared.levelWon(self.number, stars: stars) }
                Haptics.shared.success()
            }
            return
        }
        phase = session.phase
        switch phase {
        case .won(let stars):
            GameStore.shared.levelWon(number, stars: stars)
            Haptics.shared.success()
            Sound.shared.play(.win)
        case .lost:
            if !session.sleepPotion { GameStore.shared.levelLost(number) }
            Haptics.shared.error()
            Sound.shared.play(.growl)
        default: break
        }
    }

    /// stop a run, or go back to building after a result (pieces stay)
    func backToBuilding() {
        runTask?.cancel()
        runTask = nil
        session.reset()
        phase = .building
        noise = 0
        delivered = [:]
        scene.clearItems()
        scene.setBeltsMoving(false)
        scene.setBuilding(true)
        boardChanged()
    }

    func stop() { backToBuilding() }

    // MARK: boosters (gems or owned)

    func boosterExtraBelt() {
        guard phase == .building, GameStore.shared.useBooster("extraBelt") else { Haptics.shared.warning(); return }
        session.grant(.belt)
        Haptics.shared.success()
        boardChanged()
    }

    /// after the dragon woke: keep the board, the dragon sleeps through the next run
    func boosterSleepPotion() {
        guard GameStore.shared.useBooster("sleepPotion") else { Haptics.shared.warning(); return }
        backToBuilding()
        session.sleepPotion = true
        Haptics.shared.success()
    }
}
