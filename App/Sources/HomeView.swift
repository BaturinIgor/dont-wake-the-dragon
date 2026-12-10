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

enum Screen: Equatable { case home, cave, album, daily }

/// Home ↔ level. First launch goes straight into level 1 (no menu), as the concept's first 30 minutes say.
struct RootView: View {
    @ObservedObject private var store = GameStore.shared
    @State private var playing: Int?
    @State private var screen: Screen = .home
    @State private var showList = false
    @State private var noLives = false

    var body: some View {
        ZStack {
            if let n = playing {
                LevelView(level: n, onExit: { playing = nil }, onNext: { next in
                    playing = nil
                    if next <= LevelPack.count { DispatchQueue.main.async { tryPlay(next) } }
                })
                .id(n)
                .transition(.opacity)
            } else {
                switch screen {
                case .home: HomeView(onPlay: tryPlay, onList: { showList = true }, onScreen: { screen = $0 })
                case .cave: CaveView(onBack: { screen = .home })
                case .album: AlbumView(onBack: { screen = .home })
                case .daily: DailyView(onBack: { screen = .home })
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
        .sheet(isPresented: $showList) {
            LevelListView { n in showList = false; tryPlay(n) }
        }
        .onAppear {
            Haptics.shared.prepare()
            if store.state.unlocked == 1 && store.state.stars.isEmpty { playing = 1 }
        }
    }

    private func tryPlay(_ n: Int) {
        if store.meta.canPlay(store.state, level: n, now: Date()) { playing = n } else { noLives = true }
    }
}

// MARK: - top bar with resources

struct ResourceBar: View {
    @ObservedObject private var store = GameStore.shared

    var body: some View {
        HStack(spacing: 8) {
            chip(icon: "coin_gold", system: "circle.fill", color: Color(Palette.gold), text: shortNumber(store.state.gold))
            chip(icon: "ruby", system: "diamond.fill", color: .pink, text: "\(store.state.gems)")
            chip(icon: nil, system: "heart.fill", color: Color(Palette.danger), text: livesText)
        }
        .padding(.horizontal, 12)
    }

    private var livesText: String {
        let l = store.lives
        guard let next = l.nextIn else { return "\(l.count)" }
        return "\(l.count) · \(Int(next) / 60):" + String(format: "%02d", Int(next) % 60)
    }

    private func chip(icon: String?, system: String, color: Color, text: String) -> some View {
        HStack(spacing: 5) {
            if let i = icon, SpriteBank.shared.image(i) != nil {
                ItemIcon(id: i).frame(width: 24, height: 24)
            } else {
                Image(systemName: system).foregroundColor(color).font(.system(size: 16, weight: .bold))
            }
            Text(text).font(.system(size: 16, weight: .heavy, design: .rounded)).foregroundColor(.white).monospacedDigit()
        }
        .padding(.horizontal, 10).padding(.vertical, 7)
        .background(Capsule().fill(Color.black.opacity(0.45)))
    }
}

struct HomeView: View {
    @ObservedObject private var store = GameStore.shared
    let onPlay: (Int) -> Void
    let onList: () -> Void
    let onScreen: (Screen) -> Void

    var body: some View {
        ZStack {
            CaveBackground()
            VStack(spacing: 14) {
                ResourceBar()
                Spacer(minLength: 0)
                Text(L10n.t("title"))
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(Color(Palette.gold))
                    .shadow(color: .black, radius: 0, x: 0, y: 3)
                    .multilineTextAlignment(.center)
                HoardPreview(stage: store.dragonStage).frame(height: 240)
                Text(L10n.t("dragon.\(store.dragonStage)"))
                    .font(.system(size: 16, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.8))
                Spacer(minLength: 0)
                playButton
                HStack(spacing: 12) {
                    tab("cave", "mountain.2.fill", badge: store.pendingGold >= 1 ? shortNumber(store.pendingGold) : nil) { onScreen(.cave) }
                    tab("album", "book.closed.fill", badge: nil) { onScreen(.album) }
                    tab("daily", "calendar", badge: store.meta.loginRewardAvailable(store.state) ? "!" : nil) { onScreen(.daily) }
                    tab("levels", "square.grid.3x3.fill", badge: nil, action: onList)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            .padding(.top, 8)
        }
    }

    private func tab(_ key: String, _ system: String, badge: String?, action: @escaping () -> Void) -> some View {
        Button(action: { Haptics.shared.tap(); action() }) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 4) {
                    Image(systemName: system).font(.system(size: 24, weight: .bold)).foregroundColor(Color(Palette.arrow))
                    Text(L10n.t(key)).font(.system(size: 12, weight: .bold, design: .rounded)).foregroundColor(.white)
                }
                .frame(maxWidth: .infinity, minHeight: 66)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color.black.opacity(0.45)))
                if let b = badge {
                    Text(b).font(.system(size: 11, weight: .heavy, design: .rounded)).foregroundColor(.white)
                        .padding(.horizontal, 6).padding(.vertical, 3)
                        .background(Capsule().fill(Color(Palette.danger)))
                        .offset(x: 4, y: -6)
                }
            }
        }
        .buttonStyle(PressableStyle())
    }

    /// Big Play button coloured by difficulty: green normal, orange hard, red boss (as Igor asked in «Жуки»)
    private var playButton: some View {
        let n = store.current
        let color: Color
        switch LevelPack.difficulty(n) {
        case .normal: color = Color(Palette.good)
        case .hard: color = .orange
        case .boss: color = Color(Palette.danger)
        }
        return Button(action: { Haptics.shared.medium(); onPlay(n) }) {
            VStack(spacing: 2) {
                Text(L10n.level(n)).font(.system(size: 30, weight: .black, design: .rounded))
                if LevelPack.difficulty(n) != .normal {
                    Text(L10n.t(LevelPack.difficulty(n) == .boss ? "boss" : "hard"))
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                }
            }
            .foregroundColor(.white)
            .shadow(color: .black.opacity(0.4), radius: 0, x: 0, y: 2)
            .frame(maxWidth: .infinity, minHeight: 84)
            .background(RoundedRectangle(cornerRadius: 26).fill(color))
            .overlay(RoundedRectangle(cornerRadius: 26).stroke(Color.black.opacity(0.35), lineWidth: 4))
        }
        .buttonStyle(PressableStyle())
        .padding(.horizontal, 36)
    }
}

/// The dragon on its hoard. Placeholder until the Gemini dragon sprites are in.
struct HoardPreview: View {
    let stage: Int
    @State private var breathe = false
    private let pile = ["coin_gold", "crown", "ingot_gold", "goblet", "coin_gold"]

    var body: some View {
        ZStack {
            if let img = SpriteBank.shared.image("dragon_\(stage)_master", group: "dragon") {
                // the four masters are drawn at similar size; scale so growing up is visible
                Image(uiImage: img).resizable().scaledToFit()
                    .scaleEffect([0.66, 0.80, 0.91, 1.0][max(0, min(3, stage - 1))], anchor: .bottom)
            } else {
                VStack(spacing: 6) {
                    Image(systemName: "moon.zzz.fill").font(.system(size: 50 + CGFloat(stage) * 8)).foregroundColor(Color(Palette.gold))
                    HStack(spacing: -10) {
                        ForEach(0..<min(pile.count, stage + 1), id: \.self) { i in
                            ItemIcon(id: pile[i]).frame(width: 60, height: 60)
                        }
                    }
                }
            }
        }
        .scaleEffect(breathe ? 1.03 : 0.98)
        .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: breathe)
        .onAppear { breathe = true }
    }
}

// MARK: - cave (idle workshops)

struct ScreenHeader: View {
    let title: String
    let onBack: () -> Void
    var body: some View {
        HStack {
            RoundIconButton(system: "chevron.left", action: onBack)
            Spacer()
            Text(title).font(.system(size: 24, weight: .black, design: .rounded)).foregroundColor(.white)
            Spacer()
            Color.clear.frame(width: 52, height: 52)
        }
        .padding(.horizontal, 14)
    }
}

struct CaveView: View {
    @ObservedObject private var store = GameStore.shared
    let onBack: () -> Void
    @State private var confirmMelt = false

    var body: some View {
        ZStack {
            CaveBackground()
            VStack(spacing: 10) {
                ScreenHeader(title: L10n.t("cave"), onBack: onBack)
                ResourceBar()
                collectCard
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(WorkshopID.allCases, id: \.self) { w in workshopRow(w) }
                        prestigeCard
                    }
                    .padding(.horizontal, 14)
                }
            }
            .padding(.top, 8)
        }
        .alert(L10n.t("prestige"), isPresented: $confirmMelt) {
            Button(L10n.t("prestige"), role: .destructive) { _ = store.prestige(); Haptics.shared.play(.stamp) }
            Button("OK", role: .cancel) {}
        } message: { Text(L10n.t("prestige.info")) }
    }

    private var collectCard: some View {
        let g = store.pendingGold
        return VStack(spacing: 8) {
            Text("+\(shortNumber(g))").font(.system(size: 30, weight: .black, design: .rounded)).foregroundColor(Color(Palette.gold))
                .monospacedDigit()
            Text("\(shortNumber(store.meta.totalIncome(store.state, now: store.now)))\(L10n.t("perhour"))")
                .font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.7))
            HStack(spacing: 10) {
                BigButton(title: L10n.t("collect"), color: Color(Palette.good)) { store.collectCave(doubled: false); Haptics.shared.success() }
                BigButton(title: L10n.t("collect2"), color: .purple) {
                    Ads.showRewarded { ok in if ok { store.collectCave(doubled: true); Haptics.shared.success() } }
                }
            }
            .disabled(g < 1)
            .opacity(g < 1 ? 0.5 : 1)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 22).fill(Color.black.opacity(0.45)))
        .padding(.horizontal, 14)
    }

    private func workshopRow(_ w: WorkshopID) -> some View {
        let lvl = store.state.workshops[w.rawValue]
        let cost = store.meta.upgradeCost(w, store.state)
        return HStack(spacing: 12) {
            workshopIcon(w)
                .frame(width: 64, height: 64)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.black.opacity(0.35)))
                .saturation(lvl == nil ? 0 : 1)
            VStack(alignment: .leading, spacing: 3) {
                Text(L10n.t("ws.\(w.rawValue)")).font(.system(size: 18, weight: .heavy, design: .rounded)).foregroundColor(.white)
                if let l = lvl {
                    Text("Lv \(l) · \(shortNumber(store.meta.income(w, store.state, now: store.now)))\(L10n.t("perhour"))")
                        .font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.7))
                } else {
                    Text("\(L10n.t("locked.at")) \(w.unlockLevel)").font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            Spacer()
            if lvl != nil, let c = cost {
                Button(action: { if store.upgrade(w) { Haptics.shared.medium() } else { Haptics.shared.warning() } }) {
                    VStack(spacing: 0) {
                        Text(L10n.t("upgrade")).font(.system(size: 12, weight: .bold, design: .rounded))
                        Text(shortNumber(c)).font(.system(size: 16, weight: .black, design: .rounded)).monospacedDigit()
                    }
                    .foregroundColor(.white)
                    .frame(width: 92, height: 50)
                    .background(RoundedRectangle(cornerRadius: 14).fill(store.state.gold >= c ? Color(Palette.good) : Color.gray))
                }
                .buttonStyle(PressableStyle())
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.black.opacity(0.4)))
        .opacity(lvl == nil ? 0.6 : 1)
    }

    /// the imp who works in this workshop (Gemini masters), hammer symbol until the art is there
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
            Image(uiImage: img).resizable().scaledToFit().padding(3)
        } else {
            Image(systemName: "hammer.fill").font(.system(size: 26)).foregroundColor(Color(Palette.arrow))
        }
    }

    private var prestigeCard: some View {
        let runes = store.meta.runesOnPrestige(store.state)
        return VStack(spacing: 6) {
            Text(L10n.t("prestige")).font(.system(size: 18, weight: .heavy, design: .rounded)).foregroundColor(.white)
            Text("\(L10n.t("runes")): \(store.state.runes)  (+\(runes))").font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(Color(Palette.gold))
            if runes > 0 {
                BigButton(title: L10n.t("prestige"), color: .orange) { confirmMelt = true }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.black.opacity(0.4)))
    }
}

// MARK: - album

struct AlbumView: View {
    @ObservedObject private var store = GameStore.shared
    let onBack: () -> Void
    private let cols = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        ZStack {
            CaveBackground()
            VStack(spacing: 10) {
                ScreenHeader(title: L10n.t("album"), onBack: onBack)
                Text("\(L10n.t("sparkles")): \(store.state.sparkles)").font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(Color(Palette.gold))
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(Catalog.albums.indices, id: \.self) { ai in albumSection(ai) }
                    }
                    .padding(.horizontal, 14)
                }
            }
            .padding(.top, 8)
        }
        .onAppear { store.claimAlbums() }
    }

    private func albumSection(_ ai: Int) -> some View {
        let a = Catalog.albums[ai]
        let pr = store.meta.albumProgress(a.id, store.state)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(a.id.capitalized).font(.system(size: 18, weight: .heavy, design: .rounded)).foregroundColor(.white)
                Spacer()
                Text("\(pr.have)/\(pr.total)").font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(pr.have == pr.total ? Color(Palette.good) : .white.opacity(0.7))
            }
            LazyVGrid(columns: cols, spacing: 8) {
                ForEach(a.items, id: \.self) { id in card(id) }
            }
        }
    }

    private func card(_ id: String) -> some View {
        let owned = (store.state.cards[id] ?? 0) > 0
        let rarity = Catalog.cardByID[id]?.rarity ?? 0
        let frame: [Color] = [.gray, .blue, .purple, Color(Palette.gold), .red]
        let copies = store.state.cards[id] ?? 0
        return ZStack(alignment: .bottomTrailing) {
            ItemIcon(id: id)
                .padding(8)
                .saturation(owned ? 1 : 0)
                .opacity(owned ? 1 : 0.25)
                .frame(maxWidth: .infinity, minHeight: 76)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.black.opacity(0.45)))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(frame[min(rarity, 4)].opacity(owned ? 1 : 0.3), lineWidth: 3))
            if copies > 1 {
                Text("x\(copies)").font(.system(size: 11, weight: .heavy, design: .rounded)).foregroundColor(.white)
                    .padding(3).background(Capsule().fill(Color.black.opacity(0.6))).offset(x: -4, y: -4)
            }
        }
    }
}

// MARK: - daily

struct DailyView: View {
    @ObservedObject private var store = GameStore.shared
    let onBack: () -> Void

    var body: some View {
        ZStack {
            CaveBackground()
            VStack(spacing: 10) {
                ScreenHeader(title: L10n.t("daily"), onBack: onBack)
                ResourceBar()
                ScrollView {
                    VStack(spacing: 12) {
                        section(L10n.t("login")) { loginRow }
                        section(L10n.t("quests")) { questList }
                        section(L10n.t("ladder")) { ladder }
                    }
                    .padding(.horizontal, 14)
                }
            }
            .padding(.top, 8)
        }
    }

    private var loginIndex: Int { (max(1, store.state.loginStreak) - 1) % store.meta.cfg.gemsDailyLogin.count }

    private var loginRow: some View {
        VStack(spacing: 8) {
            HStack {
                ForEach(0..<store.meta.cfg.gemsDailyLogin.count, id: \.self) { d in
                    let past = d < loginIndex || (d == loginIndex && !store.meta.loginRewardAvailable(store.state))
                    VStack(spacing: 2) {
                        Text("\(d + 1)").font(.system(size: 11, weight: .bold, design: .rounded))
                        Image(systemName: d == 6 ? "gift.fill" : "diamond.fill").font(.system(size: 14))
                        Text("\(store.meta.cfg.gemsDailyLogin[d])").font(.system(size: 11, weight: .heavy, design: .rounded))
                    }
                    .foregroundColor(past ? .white.opacity(0.35) : .white)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(RoundedRectangle(cornerRadius: 10).fill(d == loginIndex ? Color.orange.opacity(0.6) : Color.black.opacity(0.35)))
                }
            }
            if store.meta.loginRewardAvailable(store.state) {
                BigButton(title: L10n.t("claim"), color: Color(Palette.good)) { store.claimLogin() }
            }
        }
    }

    private var questList: some View {
        VStack(spacing: 6) {
            ForEach(store.state.quests) { q in
                HStack {
                    Text(L10n.t("q.\(q.kind.rawValue)")).font(.system(size: 15, weight: .bold, design: .rounded)).foregroundColor(.white)
                    Spacer()
                    if q.claimed {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(Color(Palette.good))
                    } else if q.done {
                        Button(L10n.t("claim")) { store.claimQuest(q.kind) }
                            .font(.system(size: 15, weight: .heavy, design: .rounded)).foregroundColor(.white)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(Capsule().fill(Color(Palette.good)))
                    } else {
                        Text("\(q.progress)/\(q.target)").font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(.white.opacity(0.7)).monospacedDigit()
                    }
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.black.opacity(0.3)))
            }
        }
    }

    private var ladder: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                ForEach(store.meta.cfg.adLadder, id: \.self) { step in
                    let reached = store.state.adsToday >= step
                    let claimed = store.state.ladderClaimed.contains(step)
                    Button(action: { store.claimLadder(step) }) {
                        VStack(spacing: 2) {
                            Text("\(step)").font(.system(size: 16, weight: .black, design: .rounded))
                            Image(systemName: claimed ? "checkmark" : step >= 10 ? "shippingbox.fill" : "gift.fill")
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(RoundedRectangle(cornerRadius: 12)
                            .fill(claimed ? Color.gray.opacity(0.4) : reached ? Color(Palette.good) : Color.black.opacity(0.35)))
                    }
                    .disabled(!reached || claimed)
                }
            }
            BigButton(title: "\(L10n.t("watch")) (\(store.state.adsToday))", color: .purple) {
                Ads.showRewarded { _ in Haptics.shared.success() }
            }
        }
    }

    private func section<C: View>(_ title: String, @ViewBuilder _ content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.system(size: 18, weight: .heavy, design: .rounded)).foregroundColor(Color(Palette.gold))
            content()
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.black.opacity(0.4)))
    }
}

// MARK: - overlays

struct RewardOverlay: View {
    let reward: Reward
    let onDone: () -> Void
    @State private var pop = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea().onTapGesture(perform: onDone)
            VStack(spacing: 14) {
                Text(L10n.t("reward")).font(.system(size: 28, weight: .black, design: .rounded)).foregroundColor(Color(Palette.gold))
                VStack(spacing: 8) {
                    if reward.gold > 0 { line(icon: "coin_gold", text: "+\(shortNumber(reward.gold))") }
                    if reward.gems > 0 { line(icon: "ruby", text: "+\(reward.gems)") }
                    ForEach(reward.cards, id: \.self) { c in line(icon: c, text: L10n.t("album")) }
                    ForEach(reward.imps, id: \.self) { i in line(icon: nil, text: i) }
                    ForEach(reward.boosters.keys.sorted(), id: \.self) { b in
                        line(icon: nil, text: "+\(reward.boosters[b] ?? 0) " + L10n.t("booster.\(b)"))
                    }
                    if let c = reward.chest { line(icon: "chest_small", text: c) }
                }
                .scaleEffect(pop ? 1 : 0.6)
                .animation(.spring(response: 0.35, dampingFraction: 0.55), value: pop)
                BigButton(title: L10n.t("ok"), color: Color(Palette.good), action: onDone)
            }
            .padding(24)
            .background(RoundedRectangle(cornerRadius: 28).fill(Color(red: 0.20, green: 0.14, blue: 0.12)))
            .overlay(RoundedRectangle(cornerRadius: 28).stroke(Color(Palette.gold).opacity(0.6), lineWidth: 3))
            .padding(32)
        }
        .onAppear { pop = true; Haptics.shared.play(.win) }
    }

    private func line(icon: String?, text: String) -> some View {
        HStack(spacing: 10) {
            if let i = icon { ItemIcon(id: i).frame(width: 40, height: 40) }
            Text(text).font(.system(size: 20, weight: .heavy, design: .rounded)).foregroundColor(.white)
        }
    }
}

struct NoLivesCard: View {
    @ObservedObject private var store = GameStore.shared
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea().onTapGesture(perform: onClose)
            VStack(spacing: 14) {
                Text(L10n.t("nolives")).font(.system(size: 26, weight: .black, design: .rounded)).foregroundColor(.white)
                if let next = store.lives.nextIn {
                    Text("\(L10n.t("wait")) \(Int(next) / 60):\(String(format: "%02d", Int(next) % 60))")
                        .font(.system(size: 17, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.8)).monospacedDigit()
                }
                BigButton(title: "\(L10n.t("refill")) · \(store.meta.cfg.lifeRefillGems)", color: Color(Palette.good)) {
                    if store.refillLives() { onClose() } else { Haptics.shared.warning() }
                }
            }
            .padding(24)
            .background(RoundedRectangle(cornerRadius: 28).fill(Color(red: 0.20, green: 0.14, blue: 0.12)))
            .padding(32)
        }
    }
}

struct LevelListView: View {
    @ObservedObject private var store = GameStore.shared
    let onPick: (Int) -> Void
    private let cols = Array(repeating: GridItem(.flexible(), spacing: 10), count: 5)

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVGrid(columns: cols, spacing: 10) {
                    ForEach(1...LevelPack.count, id: \.self) { n in cell(n) }
                }
                .padding(16)
            }
            .background(Color(Palette.caveDark).ignoresSafeArea())
            .onAppear { proxy.scrollTo(store.current, anchor: .center) }
        }
    }

    private func cell(_ n: Int) -> some View {
        let open = n <= store.state.unlocked
        let got = store.state.stars[n] ?? 0
        let fill = n % 10 == 0 ? Color(Palette.danger).opacity(open ? 0.8 : 0.3) : Color(Palette.beltPlaced).opacity(open ? 1 : 0.5)
        return Button(action: { if open { onPick(n) } }) {
            VStack(spacing: 2) {
                Text("\(n)").font(.system(size: 18, weight: .heavy, design: .rounded))
                HStack(spacing: 1) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: "star.fill").font(.system(size: 8))
                            .foregroundColor(i < got ? Color(Palette.gold) : .white.opacity(0.2))
                    }
                }
            }
            .foregroundColor(open ? .white : .white.opacity(0.35))
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(RoundedRectangle(cornerRadius: 14).fill(fill))
        }
        .id(n)
        .disabled(!open)
    }
}
