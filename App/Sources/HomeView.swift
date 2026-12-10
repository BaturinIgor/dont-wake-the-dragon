import SwiftUI
import HoardCore

@main
struct DragonApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup { RootView() }
            .onChange(of: scenePhase) { phase in
                if phase == .active { GameStore.shared.onForeground() }
            }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask { .portrait }
}

/// Rewarded video. Stub until the AdMob app for this game exists (the «Жуки» AdsService plugs in here).
@MainActor
enum Ads {
    static func showRewarded(_ done: @escaping (Bool) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            GameStore.shared.adWatched()
            done(true)
        }
    }
}

enum Screen: Equatable { case home, cave, album, daily, map }

/// Home ↔ level. First launch goes straight into level 1 (no menu), as the concept's first 30 minutes say.
struct RootView: View {
    @ObservedObject private var store = GameStore.shared
    @State private var playing: Int?
    @State private var screen: Screen = .home
    @State private var noLives = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let n = playing {
                LevelView(level: n, onExit: { playing = nil; screen = .map }, onNext: { next in
                    playing = nil
                    if next <= LevelPack.count { DispatchQueue.main.async { tryPlay(next) } }
                })
                .id(n)
                .transition(.opacity)
            } else {
                switch screen {
                case .home: HomeView(onPlay: tryPlay, onScreen: { screen = $0 })
                case .cave: CaveView(onBack: { screen = .home })
                case .album: AlbumView(onBack: { screen = .home })
                case .daily: DailyView(onBack: { screen = .home })
                case .map: MapView(onBack: { screen = .home }, onPick: tryPlay)
                }
            }
            if let r = store.pendingRewards.first, playing == nil {
                RewardOverlay(reward: r) { store.rewardShown() }
            }
            if noLives {
                NoLivesCard(onClose: { noLives = false })
            }
        }
        .animation(.easeInOut(duration: 0.25), value: playing)
        .animation(.easeInOut(duration: 0.2), value: screen)
        .onAppear {
            Haptics.shared.prepare()
            Sound.shared.music("main")
            if store.state.unlocked == 1 && store.state.stars.isEmpty { playing = 1 }
        }
    }

    private func tryPlay(_ n: Int) {
        if store.meta.canPlay(store.state, level: n, now: Date()) { playing = n } else { noLives = true }
    }
}

/// Background picture of the location a level belongs to (120 levels each).
enum Location {
    static let backgrounds = ["bg_cave", "bg_volcano", "bg_ice", "bg_lake", "bg_sky"]
    static func background(level n: Int) -> String { backgrounds[min(backgrounds.count - 1, max(0, (n - 1) / 120))] }
}

// MARK: - top bar with resources

struct ResourceBar: View {
    @ObservedObject private var store = GameStore.shared
    @Environment(\.ui) private var ui

    var body: some View {
        HStack(spacing: ui.s(8)) {
            CounterPlate(icon: "icon_gold", text: shortNumber(store.state.gold))
            CounterPlate(icon: "icon_gem", text: "\(store.state.gems)")
            CounterPlate(icon: "icon_heart", text: livesText)
        }
    }

    private var livesText: String {
        let l = store.lives
        guard let next = l.nextIn else { return "\(l.count)" }
        return "\(l.count) · \(Int(next) / 60):" + String(format: "%02d", Int(next) % 60)
    }
}

struct HomeView: View {
    let onPlay: (Int) -> Void
    let onScreen: (Screen) -> Void
    var body: some View {
        AdaptiveScreen(background: Location.background(level: GameStore.shared.current)) {
            HomeContent(onPlay: onPlay, onScreen: onScreen)
        }
    }
}

private struct HomeContent: View {
    @ObservedObject private var store = GameStore.shared
    let onPlay: (Int) -> Void
    let onScreen: (Screen) -> Void
    @Environment(\.ui) private var ui

    var body: some View {
        VStack(spacing: ui.s(ui.compactHeight ? 8 : 12)) {
            ResourceBar()
            if let img = SpriteBank.shared.image("logo_dragon", group: "ui") {
                Image(uiImage: img).resizable().scaledToFit().frame(maxHeight: ui.s(ui.compactHeight ? 90 : 130))
            } else {
                GameText(L10n.t("title"), size: 34, color: Color(Palette.gold), title: true)
            }
            HoardPreview(stage: store.dragonStage).frame(maxHeight: ui.s(300))
            GameText(L10n.t("dragon.\(store.dragonStage)"), size: 16, title: true)
                .padding(.horizontal, ui.s(18)).padding(.vertical, ui.s(4))
                .background(KitBackground(art: .plate))
            Spacer(minLength: 0)
            playButton
            HStack(spacing: ui.s(8)) {
                tab("cave", "hammer.fill", badge: store.pendingGold >= 1 ? shortNumber(store.pendingGold) : nil) { onScreen(.cave) }
                tab("album", "book.closed.fill", badge: nil) { onScreen(.album) }
                tab("daily", "calendar", badge: store.meta.loginRewardAvailable(store.state) ? "!" : nil) { onScreen(.daily) }
                tab("map", "square.grid.3x3.fill", badge: nil) { onScreen(.map) }
            }
        }
        .padding(.horizontal, ui.s(12))
        .padding(.vertical, ui.s(6))
    }

    private func tab(_ key: String, _ system: String, badge: String?, action: @escaping () -> Void) -> some View {
        Button(action: { Haptics.shared.tap(); action() }) {
            VStack(spacing: 0) {
                GameIcon(sf: system, size: ui.s(26))
                GameText(L10n.t(key), size: 12)
            }
            .frame(maxWidth: .infinity, minHeight: ui.s(70))
            .background(KitBackground(art: .tabOff))
            .overlay(alignment: .topTrailing) {
                if let b = badge { NoticeBadge(text: b).offset(x: ui.s(4), y: ui.s(-8)) }
            }
        }
        .buttonStyle(PressableStyle())
    }

    /// Big Play button coloured by difficulty: green normal, gold hard, red boss
    private var playButton: some View {
        let n = store.current
        let d = LevelPack.difficulty(n)
        return ArtButton(title: L10n.level(n),
                         subtitle: d == .normal ? nil : L10n.t(d == .boss ? "boss" : "hard"),
                         art: d == .normal ? .green : d == .hard ? .gold : .red,
                         icon: "icon_play", height: 84) { Haptics.shared.medium(); onPlay(n) }
            .padding(.horizontal, ui.s(30))
    }
}

/// The dragon on its hoard (the hoard art already has the dragon in it, one picture per stage).
struct HoardPreview: View {
    let stage: Int
    @State private var breathe = false

    var body: some View {
        Group {
            if let pile = SpriteBank.shared.image("st_hoard_\(max(1, min(4, stage)))", group: "stations") {
                Image(uiImage: pile).resizable().scaledToFit()
            } else if let img = SpriteBank.shared.image("dragon_\(stage)_master", group: "dragon") {
                Image(uiImage: img).resizable().scaledToFit()
            }
        }
        .scaleEffect(breathe ? 1.03 : 0.98, anchor: .bottom)
        .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: breathe)
        .onAppear { breathe = true }
    }
}

// MARK: - level map (one location page at a time instead of 600 cells)

struct MapView: View {
    let onBack: () -> Void
    let onPick: (Int) -> Void
    @State private var page = (GameStore.shared.current - 1) / MapView.perPage

    static let perPage = 15
    private var pages: Int { (LevelPack.count + Self.perPage - 1) / Self.perPage }

    var body: some View {
        AdaptiveScreen(background: Location.background(level: page * Self.perPage + 1), dim: 0.2) {
            MapContent(page: $page, pages: pages, onBack: onBack, onPick: onPick)
        }
    }
}

private struct MapContent: View {
    @ObservedObject private var store = GameStore.shared
    @Binding var page: Int
    let pages: Int
    let onBack: () -> Void
    let onPick: (Int) -> Void
    @Environment(\.ui) private var ui
    @State private var pulse = false

    var body: some View {
        let first = page * MapView.perPage + 1
        let last = min(LevelPack.count, first + MapView.perPage - 1)
        VStack(spacing: ui.s(8)) {
            ScreenHeader(title: "\(L10n.t("map")) · \(first)–\(last)", onBack: onBack)
            GeometryReader { g in
                let pts = points(count: last - first + 1, in: g.size)
                ZStack {
                    Path { p in
                        guard let f = pts.first else { return }
                        p.move(to: f)
                        for q in pts.dropFirst() { p.addLine(to: q) }
                    }
                    .stroke(Color(red: 0.95, green: 0.78, blue: 0.40).opacity(0.8),
                            style: StrokeStyle(lineWidth: ui.s(6), lineCap: .round, lineJoin: .round, dash: [ui.s(2), ui.s(12)]))
                    .shadow(color: .black.opacity(0.7), radius: 2)
                    ForEach(Array(pts.enumerated()), id: \.offset) { i, pt in
                        node(first + i).position(pt)
                    }
                }
            }
            HStack(spacing: ui.s(10)) {
                ArtButton(title: L10n.t("earlier"), art: .wood, height: 52) { page = max(0, page - 1) }
                    .disabled(page == 0)
                ArtButton(title: L10n.t("later"), art: .wood, height: 52) { page = min(pages - 1, page + 1) }
                    .disabled(page >= pages - 1 || first + MapView.perPage > store.state.unlocked)
            }
            .padding(.horizontal, ui.s(12))
        }
        .padding(.vertical, ui.s(6))
        .onAppear { pulse = true }
    }

    /// snake path bottom → top: rows of three, direction alternates, a little wobble so it feels drawn by hand
    private func points(count: Int, in size: CGSize) -> [CGPoint] {
        let perRow = 3
        let rows = max(1, (count + perRow - 1) / perRow)
        let top = ui.s(48), bottom = size.height - ui.s(48)
        let step = rows > 1 ? (bottom - top) / CGFloat(rows - 1) : 0
        return (0..<count).map { i in
            let r = i / perRow, k = i % perRow
            let col = r % 2 == 0 ? k : perRow - 1 - k
            let x = size.width * (0.2 + 0.3 * CGFloat(col))
            let y = bottom - step * CGFloat(r) - (k == 1 ? step * 0.18 : 0)
            return CGPoint(x: x, y: y)
        }
    }

    @ViewBuilder private func node(_ n: Int) -> some View {
        let open = n <= store.state.unlocked
        let current = n == store.current
        let got = store.state.stars[n] ?? 0
        let d = LevelPack.difficulty(n)
        let size = ui.s(current ? 70 : 56)
        Button(action: { if open { Haptics.shared.tap(); onPick(n) } }) {
            ZStack {
                KitBackground(art: !open ? .plate : d == .boss ? .red : current ? .green : d == .hard ? .gold : .wood)
                    .saturation(open ? 1 : 0)
                    .opacity(open ? 1 : 0.75)
                if d == .boss, let img = SpriteBank.shared.image("dragon_1_master", group: "dragon") {
                    Image(uiImage: img).resizable().scaledToFit().padding(ui.s(6)).opacity(0.35)
                }
                GameText("\(n)", size: current ? 24 : 19, color: open ? .white : .white.opacity(0.6))
            }
            .frame(width: size, height: size)
            .overlay(alignment: .bottom) {
                if open && got > 0 {
                    HStack(spacing: 0) {
                        ForEach(0..<3, id: \.self) { i in
                            UIPic(name: "icon_star", fallback: "star.fill").frame(width: ui.s(16), height: ui.s(16))
                                .saturation(i < got ? 1 : 0).opacity(i < got ? 1 : 0.4)
                        }
                    }
                    .offset(y: ui.s(10))
                }
            }
            .scaleEffect(current && pulse ? 1.08 : 1)
            .animation(current ? .easeInOut(duration: 0.8).repeatForever(autoreverses: true) : .default, value: pulse)
        }
        .buttonStyle(PressableStyle())
        .disabled(!open)
    }
}

// MARK: - cave (idle workshops)

struct CaveView: View {
    let onBack: () -> Void
    var body: some View {
        AdaptiveScreen(background: "bg_cave", dim: 0.35) { CaveContent(onBack: onBack) }
            .onAppear { Sound.shared.music("cave") }
            .onDisappear { Sound.shared.music("main") }
    }
}

private struct CaveContent: View {
    @ObservedObject private var store = GameStore.shared
    let onBack: () -> Void
    @State private var confirmMelt = false
    @Environment(\.ui) private var ui

    var body: some View {
        VStack(spacing: ui.s(10)) {
            ScreenHeader(title: L10n.t("cave"), onBack: onBack)
            ResourceBar().padding(.horizontal, ui.s(12))
            ScrollView(showsIndicators: false) {
                VStack(spacing: ui.s(10)) {
                    collectCard
                    ForEach(WorkshopID.allCases, id: \.self) { w in workshopRow(w) }
                    prestigeCard
                }
                .padding(.horizontal, ui.s(12))
                .padding(.bottom, ui.s(16))
            }
        }
        .padding(.top, ui.s(6))
        .alert(L10n.t("prestige"), isPresented: $confirmMelt) {
            Button(L10n.t("prestige"), role: .destructive) { _ = store.prestige(); Haptics.shared.play(.stamp) }
            Button("OK", role: .cancel) {}
        } message: { Text(L10n.t("prestige.info")) }
    }

    private var collectCard: some View {
        let g = store.pendingGold
        return VStack(spacing: ui.s(6)) {
            HStack(spacing: ui.s(6)) {
                UIPic(name: "icon_gold", fallback: "circle.fill").frame(width: ui.s(40), height: ui.s(40))
                GameText("+\(shortNumber(g))", size: 32, color: Color(Palette.gold)).monospacedDigit()
            }
            Text("\(shortNumber(store.meta.totalIncome(store.state, now: store.now)))\(L10n.t("perhour"))")
                .font(.game(ui.s(15), .bold)).foregroundColor(ParchmentInk.color)
            HStack(spacing: ui.s(8)) {
                ArtButton(title: L10n.t("collect"), art: .green, height: 54) { store.collectCave(doubled: false); Haptics.shared.success() }
                ArtButton(title: L10n.t("collect2"), art: .gold, icon: "icon_video", height: 54) {
                    Ads.showRewarded { ok in if ok { store.collectCave(doubled: true); Haptics.shared.success() } }
                }
            }
            .disabled(g < 1)
        }
        .frame(maxWidth: .infinity)
        .kitPanel(.parchment, padding: 16)
    }

    private func workshopRow(_ w: WorkshopID) -> some View {
        let lvl = store.state.workshops[w.rawValue]
        let cost = store.meta.upgradeCost(w, store.state)
        return HStack(spacing: ui.s(10)) {
            workshopIcon(w)
                .frame(width: ui.s(66), height: ui.s(66))
                .background(KitBackground(art: .plate))
                .saturation(lvl == nil ? 0 : 1)
            VStack(alignment: .leading, spacing: ui.s(2)) {
                GameText(L10n.t("ws.\(w.rawValue)"), size: 18)
                if let l = lvl {
                    GameText("Lv \(l) · \(shortNumber(store.meta.income(w, store.state, now: store.now)))\(L10n.t("perhour"))",
                             size: 13, color: Color(Palette.gold), weight: .bold)
                } else {
                    GameText("\(L10n.t("locked.at")) \(w.unlockLevel)", size: 13, color: .white.opacity(0.75), weight: .bold)
                }
            }
            Spacer(minLength: 0)
            if lvl != nil, let c = cost {
                ArtButton(title: shortNumber(c), subtitle: L10n.t("upgrade"), art: store.state.gold >= c ? .green : .wood,
                          icon: "icon_gold", height: 54) {
                    if store.upgrade(w) { Haptics.shared.medium() } else { Haptics.shared.warning() }
                }
                .frame(width: ui.s(126))
            }
        }
        .kitPanel(.stone, padding: 10)
        .opacity(lvl == nil ? 0.8 : 1)
    }

    @ViewBuilder private func workshopIcon(_ w: WorkshopID) -> some View {
        let role: String = {
            switch w {
            case .mine: return "miner"
            case .smelter: return "oiler"
            case .forge: return "smith"
            case .jewelry: return "jeweler"
            case .treasury: return "carrier"
            }
        }()
        if let img = SpriteBank.shared.image("imp_\(role)_master", group: "imps") {
            Image(uiImage: img).resizable().scaledToFit().padding(ui.s(4))
        } else {
            GameIcon(sf: "hammer.fill", size: ui.s(26))
        }
    }

    private var prestigeCard: some View {
        let runes = store.meta.runesOnPrestige(store.state)
        return VStack(spacing: ui.s(6)) {
            HStack(spacing: ui.s(6)) {
                UIPic(name: "icon_rune", fallback: "sparkles").frame(width: ui.s(34), height: ui.s(34))
                GameText(L10n.t("prestige"), size: 18)
            }
            GameText("\(L10n.t("runes")): \(store.state.runes)  (+\(runes))", size: 14, color: Color(Palette.gold), weight: .bold)
            if runes > 0 {
                ArtButton(title: L10n.t("prestige"), art: .gold, height: 52) { confirmMelt = true }
            }
        }
        .frame(maxWidth: .infinity)
        .kitPanel(.stone, padding: 12)
    }
}

enum ParchmentInk { static let color = Color(red: 0.30, green: 0.18, blue: 0.08) }

// MARK: - album

struct AlbumView: View {
    let onBack: () -> Void
    var body: some View {
        AdaptiveScreen(background: "bg_cave", dim: 0.35) { AlbumContent(onBack: onBack) }
            .onAppear { GameStore.shared.claimAlbums() }
    }
}

private struct AlbumContent: View {
    @ObservedObject private var store = GameStore.shared
    let onBack: () -> Void
    @Environment(\.ui) private var ui

    var body: some View {
        VStack(spacing: ui.s(8)) {
            ScreenHeader(title: L10n.t("album"), onBack: onBack)
            GameText("\(L10n.t("sparkles")): \(store.state.sparkles)", size: 15, color: Color(Palette.gold))
            ScrollView(showsIndicators: false) {
                VStack(spacing: ui.s(14)) {
                    ForEach(Catalog.albums.indices, id: \.self) { ai in albumSection(ai) }
                }
                .padding(.horizontal, ui.s(12))
                .padding(.bottom, ui.s(16))
            }
        }
        .padding(.top, ui.s(6))
    }

    private func albumSection(_ ai: Int) -> some View {
        let a = Catalog.albums[ai]
        let pr = store.meta.albumProgress(a.id, store.state)
        let cols = [GridItem(.adaptive(minimum: ui.s(70), maximum: ui.s(110)), spacing: ui.s(6))]
        return VStack(spacing: ui.s(8)) {
            HStack {
                GameText(a.id.capitalized, size: 18, color: Color(Palette.gold), title: true)
                Spacer()
                GameText("\(pr.have)/\(pr.total)", size: 15, color: pr.have == pr.total ? Color(Palette.good) : .white)
            }
            .padding(.horizontal, ui.s(14)).padding(.vertical, ui.s(6))
            .background(KitBackground(art: .wood))
            LazyVGrid(columns: cols, spacing: ui.s(6)) {
                ForEach(a.items, id: \.self) { id in card(id) }
            }
        }
        .kitPanel(.stone, padding: 8)
    }

    private func card(_ id: String) -> some View {
        let copies = store.state.cards[id] ?? 0
        let owned = copies > 0
        let rarity = Catalog.cardByID[id]?.rarity ?? 0
        let frame = ["frame_common", "frame_rare", "frame_epic", "frame_legendary", "frame_cursed"][min(rarity, 4)]
        return ZStack {
            UIPic(name: frame, fallback: "rectangle").saturation(owned ? 1 : 0.2)
            ItemIcon(id: id)
                .padding(ui.s(14))
                .saturation(owned ? 1 : 0)
                .opacity(owned ? 1 : 0.3)
        }
        .aspectRatio(0.72, contentMode: .fit)
        .overlay(alignment: .bottomTrailing) {
            if copies > 1 { NoticeBadge(text: "x\(copies)") }
        }
    }
}

// MARK: - daily

struct DailyView: View {
    let onBack: () -> Void
    var body: some View {
        AdaptiveScreen(background: "bg_cave", dim: 0.35) { DailyContent(onBack: onBack) }
    }
}

private struct DailyContent: View {
    @ObservedObject private var store = GameStore.shared
    let onBack: () -> Void
    @Environment(\.ui) private var ui

    var body: some View {
        VStack(spacing: ui.s(10)) {
            ScreenHeader(title: L10n.t("daily"), onBack: onBack)
            ResourceBar().padding(.horizontal, ui.s(12))
            ScrollView(showsIndicators: false) {
                VStack(spacing: ui.s(12)) {
                    section(L10n.t("login")) { loginRow }
                    section(L10n.t("quests")) { questList }
                    section(L10n.t("ladder")) { ladder }
                }
                .padding(.horizontal, ui.s(12))
                .padding(.bottom, ui.s(16))
            }
        }
        .padding(.top, ui.s(6))
    }

    private var loginIndex: Int { (max(1, store.state.loginStreak) - 1) % store.meta.cfg.gemsDailyLogin.count }

    private var loginRow: some View {
        let days = store.meta.cfg.gemsDailyLogin
        let available = store.meta.loginRewardAvailable(store.state)
        let cols = Array(repeating: GridItem(.flexible(), spacing: ui.s(6)), count: 4)
        return VStack(spacing: ui.s(10)) {
            LazyVGrid(columns: cols, spacing: ui.s(6)) {
                ForEach(0..<days.count, id: \.self) { d in
                    let past = d < loginIndex || (d == loginIndex && !available)
                    let today = d == loginIndex && available
                    VStack(spacing: 0) {
                        Text("\(d + 1)").font(.game(ui.s(12), .heavy)).foregroundColor(ParchmentInk.color)
                        UIPic(name: d == days.count - 1 ? "chest_gold" : "icon_gem", fallback: "diamond.fill")
                            .frame(width: ui.s(38), height: ui.s(34))
                        GameText("\(days[d])", size: 14)
                    }
                    .frame(maxWidth: .infinity, minHeight: ui.s(82))
                    .background(KitBackground(art: today ? .gold : .plate))
                    .overlay {
                        if past { UIPic(name: "badge_check", fallback: "checkmark.circle.fill").frame(width: ui.s(30), height: ui.s(30)) }
                    }
                    .opacity(past ? 0.7 : 1)
                    .scaleEffect(today ? 1.05 : 1)
                }
            }
            if available {
                ArtButton(title: L10n.t("claim"), art: .green, height: 54) { store.claimLogin() }
            }
        }
    }

    private var questList: some View {
        VStack(spacing: ui.s(8)) {
            ForEach(store.state.quests) { q in
                HStack(spacing: ui.s(8)) {
                    VStack(alignment: .leading, spacing: ui.s(4)) {
                        Text(L10n.t("q.\(q.kind.rawValue)")).font(.game(ui.s(15), .heavy)).foregroundColor(ParchmentInk.color)
                        ArtBar(value: q.target > 0 ? Double(q.progress) / Double(q.target) : 0)
                    }
                    if q.claimed {
                        UIPic(name: "badge_check", fallback: "checkmark.circle.fill").frame(width: ui.s(36), height: ui.s(36))
                    } else if q.done {
                        ArtButton(title: L10n.t("claim"), art: .green, height: 44) { store.claimQuest(q.kind) }
                            .frame(width: ui.s(104))
                    } else {
                        Text("\(q.progress)/\(q.target)").font(.game(ui.s(15), .heavy)).foregroundColor(ParchmentInk.color)
                            .monospacedDigit().frame(width: ui.s(56))
                    }
                }
            }
        }
    }

    private var ladder: some View {
        VStack(spacing: ui.s(10)) {
            HStack(spacing: ui.s(6)) {
                ForEach(store.meta.cfg.adLadder, id: \.self) { step in
                    let reached = store.state.adsToday >= step
                    let claimed = store.state.ladderClaimed.contains(step)
                    Button(action: { store.claimLadder(step) }) {
                        VStack(spacing: 0) {
                            UIPic(name: step >= 10 ? "chest_gold" : step >= 3 ? "chest_silver" : "chest_wood", fallback: "gift.fill")
                                .frame(height: ui.s(34))
                            GameText("\(step)", size: 14)
                        }
                        .frame(maxWidth: .infinity, minHeight: ui.s(66))
                        .background(KitBackground(art: reached && !claimed ? .green : .plate))
                        .overlay {
                            if claimed { UIPic(name: "badge_check", fallback: "checkmark.circle.fill").frame(width: ui.s(28), height: ui.s(28)) }
                        }
                    }
                    .buttonStyle(PressableStyle())
                    .disabled(!reached || claimed)
                }
            }
            ArtButton(title: L10n.t("watch"), subtitle: "\(store.state.adsToday)", art: .gold, icon: "icon_video", height: 56) {
                Ads.showRewarded { _ in Haptics.shared.success() }
            }
        }
    }

    private func section<C: View>(_ title: String, @ViewBuilder _ content: () -> C) -> some View {
        VStack(spacing: ui.s(8)) {
            GameText(title, size: 19, color: Color(Palette.gold), title: true)
                .frame(maxWidth: .infinity, minHeight: ui.s(40))
                .background(KitBackground(art: .wood))
            content()
        }
        .kitPanel(.parchment, padding: 24)
    }
}

// MARK: - overlays

struct RewardOverlay: View {
    let reward: Reward
    let onDone: () -> Void
    var body: some View {
        Popup(onDismiss: onDone) { RewardCard(reward: reward, onDone: onDone) }
    }
}

private struct RewardCard: View {
    let reward: Reward
    let onDone: () -> Void
    @State private var pop = false
    @Environment(\.ui) private var ui

    var body: some View {
        VStack(spacing: ui.s(12)) {
            GameText(L10n.t("reward"), size: 30, color: Color(Palette.gold), title: true)
            UIPic(name: reward.chest == nil ? "chest_gold_open" : "chest_\(reward.chest!)", fallback: "gift.fill")
                .frame(height: ui.s(110))
            VStack(spacing: ui.s(6)) {
                if reward.gold > 0 { line(pic: "icon_gold", text: "+\(shortNumber(reward.gold))") }
                if reward.gems > 0 { line(pic: "icon_gem", text: "+\(reward.gems)") }
                ForEach(reward.cards, id: \.self) { c in line(item: c, text: L10n.t("album")) }
                ForEach(reward.boosters.keys.sorted(), id: \.self) { b in
                    line(pic: b == "extraBelt" ? "icon_add_belt" : b == "sleepPotion" ? "icon_sleep_potion" : "icon_hint",
                         text: "+\(reward.boosters[b] ?? 0) " + L10n.t("booster.\(b)"))
                }
            }
            .scaleEffect(pop ? 1 : 0.6)
            .animation(.spring(response: 0.35, dampingFraction: 0.55), value: pop)
            ArtButton(title: L10n.t("ok"), art: .green, height: 58, action: onDone)
        }
        .kitPanel(.parchment, padding: 22)
        .onAppear { pop = true; Haptics.shared.play(.win) }
    }

    private func line(pic name: String? = nil, item: String? = nil, text: String) -> some View {
        HStack(spacing: ui.s(10)) {
            if let n = name { UIPic(name: n).frame(width: ui.s(38), height: ui.s(38)) }
            if let i = item { ItemIcon(id: i).frame(width: ui.s(38), height: ui.s(38)) }
            Text(text).font(.game(ui.s(20), .heavy)).foregroundColor(ParchmentInk.color)
        }
    }
}

struct NoLivesCard: View {
    let onClose: () -> Void
    var body: some View {
        Popup(onDismiss: onClose) { NoLivesContent(onClose: onClose) }
    }
}

private struct NoLivesContent: View {
    @ObservedObject private var store = GameStore.shared
    let onClose: () -> Void
    @Environment(\.ui) private var ui

    var body: some View {
        VStack(spacing: ui.s(12)) {
            GameText(L10n.t("nolives"), size: 26, title: true)
            UIPic(name: "icon_heart", fallback: "heart.fill").frame(width: ui.s(90), height: ui.s(90)).saturation(0.3)
            if let next = store.lives.nextIn {
                Text("\(L10n.t("wait")) \(Int(next) / 60):\(String(format: "%02d", Int(next) % 60))")
                    .font(.game(ui.s(17), .bold)).foregroundColor(ParchmentInk.color).monospacedDigit()
            }
            ArtButton(title: L10n.t("refill"), subtitle: "\(store.meta.cfg.lifeRefillGems)", art: .green, icon: "icon_gem", height: 60) {
                if store.refillLives() { onClose() } else { Haptics.shared.warning() }
            }
        }
        .kitPanel(.parchment, padding: 22)
    }
}
