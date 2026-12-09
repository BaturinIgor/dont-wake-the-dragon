import Foundation
import SwiftUI
import HoardCore

/// Owns the one PlayerState. Every change goes through `update`, which saves JSON to Application Support
/// right away and mirrors it to iCloud key-value storage (same approach as «Жуки»).
@MainActor
final class GameStore: ObservableObject {
    static let shared = GameStore()

    @Published private(set) var state: PlayerState
    /// rewards waiting to be shown (chest opening, level reward, daily gift)
    @Published var pendingRewards: [Reward] = []
    @Published var now = Date()

    var meta: Meta
    private let url: URL?
    private var clock: Timer?

    init(fileURL: URL? = GameStore.defaultURL) {
        url = fileURL
        meta = Meta(config: .standard)
        var loaded = PlayerState()
        if let u = fileURL, let data = try? Data(contentsOf: u), let s = try? JSONDecoder().decode(PlayerState.self, from: data) {
            loaded = s
        } else if let cloud = NSUbiquitousKeyValueStore.default.data(forKey: "player_state_v1"),
                  let s = try? JSONDecoder().decode(PlayerState.self, from: cloud) {
            loaded = s
        }
        state = loaded
        meta.rollover(p: &state, now: Date())
        meta.refreshLives(&state, now: Date())
        clock = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.now = Date() }
        }
    }

    nonisolated static var defaultURL: URL? {
        let fm = FileManager.default
        guard let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return nil }
        let dir = base.appendingPathComponent("Dragon", isDirectory: true)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("save.json")
    }

    func update(_ body: (inout PlayerState, inout Meta) -> Void) {
        var s = state
        body(&s, &meta)
        state = s
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        if let u = url { try? data.write(to: u, options: .atomic) }
        NSUbiquitousKeyValueStore.default.set(data, forKey: "player_state_v1")
    }

    // MARK: conveniences used by the views

    var current: Int { min(state.unlocked, LevelPack.count) }
    var lives: (count: Int, nextIn: TimeInterval?) { meta.lives(state, now: now) }
    var dragonStage: Int { meta.dragonStage(state) }
    var pendingGold: Double { meta.pending(state, now: now) }

    func onForeground() {
        update { p, m in
            m.rollover(p: &p, now: Date())
            m.refreshLives(&p, now: Date())
        }
    }

    func levelWon(_ n: Int, stars: Int) {
        let items = LevelPack.level(n).map { Array($0.orders.keys) } ?? []
        var reward = Reward()
        update { p, m in reward = m.win(level: n, stars: stars, items: items, p: &p, now: Date()) }
        pendingRewards.append(reward)
    }

    func levelLost(_ n: Int) {
        update { p, m in m.lose(level: n, p: &p, now: Date()) }
    }

    func openChest(_ kind: String) {
        var r = Reward()
        update { p, m in r = m.openChest(kind, p: &p) }
        pendingRewards.append(r)
    }

    func collectCave(doubled: Bool) {
        var r = Reward()
        update { p, m in r = m.collect(p: &p, now: Date(), doubled: doubled) }
        if !r.isEmpty { pendingRewards.append(r) }
    }

    func upgrade(_ w: WorkshopID) -> Bool {
        var ok = false
        update { p, m in ok = m.upgrade(w, p: &p) }
        return ok
    }

    func useBooster(_ id: String) -> Bool {
        var ok = false
        update { p, m in ok = m.useBooster(id, p: &p) }
        return ok
    }

    func claimLogin() {
        var r: Reward?
        update { p, m in r = m.claimLogin(p: &p) }
        if let r = r { pendingRewards.append(r) }
    }

    func claimQuest(_ k: Quest.Kind) {
        var r: Reward?
        update { p, m in r = m.claimQuest(k, p: &p) }
        if let r = r { pendingRewards.append(r) }
    }

    func adWatched() { update { p, m in m.adWatched(p: &p) } }

    func claimLadder(_ step: Int) {
        var r: Reward?
        update { p, m in r = m.claimLadder(step: step, p: &p) }
        if let r = r { pendingRewards.append(r) }
    }

    func claimAlbums() {
        var r = Reward()
        update { p, m in r = m.claimAlbums(p: &p) }
        if !r.isEmpty { pendingRewards.append(r) }
    }

    func prestige() -> Int {
        var n = 0
        update { p, m in n = m.prestige(p: &p, now: Date()) }
        return n
    }

    func refillLives() -> Bool {
        var ok = false
        update { p, m in ok = m.refillLives(p: &p) }
        return ok
    }

    /// a reward was shown; a chest inside it opens next
    func rewardShown() {
        guard !pendingRewards.isEmpty else { return }
        let r = pendingRewards.removeFirst()
        if let c = r.chest { openChest(c) }
    }

    #if DEBUG
    func debugUnlockAll() { update { p, _ in p.unlocked = LevelPack.count; p.gold += 1_000_000; p.gems += 1000 } }
    #endif
}

/// Short number format: 1.2K, 3.4M, 5.6B
func shortNumber(_ v: Double) -> String {
    let a = abs(v)
    switch a {
    case ..<1_000: return String(Int(v))
    case ..<1_000_000: return String(format: "%.1fK", v / 1_000)
    case ..<1_000_000_000: return String(format: "%.1fM", v / 1_000_000)
    case ..<1_000_000_000_000: return String(format: "%.1fB", v / 1_000_000_000)
    default: return String(format: "%.1fT", v / 1_000_000_000_000)
    }
}
