import SwiftUI
import SpriteKit
import HoardCore

/// One puzzle level. Everything sits in one adaptive column (UIScale), so it fits every iPhone and iPad.
struct LevelView: View {
    @StateObject private var c: LevelController
    let onExit: () -> Void
    let onNext: (Int) -> Void

    init(level: Int, onExit: @escaping () -> Void, onNext: @escaping (Int) -> Void) {
        _c = StateObject(wrappedValue: LevelController(level: level))
        self.onExit = onExit
        self.onNext = onNext
    }

    /// screenshots / previews: show a prepared controller
    init(controller: LevelController) {
        _c = StateObject(wrappedValue: controller)
        self.onExit = {}
        self.onNext = { _ in }
    }

    var body: some View {
        ZStack {
            AdaptiveScreen(background: "bg_cave", dim: 0.25) { LevelContent(c: c, onExit: onExit) }
            if case .won(let stars) = c.phase {
                Popup {
                    ResultCard(won: true, stars: stars, title: L10n.t("won"), subtitle: L10n.level(c.number),
                               primary: L10n.t("next"), secondary: L10n.t("retry"),
                               onPrimary: { onNext(c.number + 1) }, onSecondary: { c.backToBuilding() }, onHome: { c.stop(); onExit() })
                }
            } else if case .lost(let why) = c.phase {
                Popup {
                    ResultCard(won: false, stars: 0, title: L10n.t("lost.title"),
                               subtitle: L10n.t(why == .dragonWoke ? "woke" : why == .outOfBreath ? "breath" : "orders"),
                               primary: L10n.t("retry"),
                               secondary: why == .dragonWoke ? "\(L10n.t("potion")) · \(GameStore.shared.meta.price("sleepPotion"))" : nil,
                               onPrimary: { c.backToBuilding() }, onSecondary: { c.boosterSleepPotion() }, onHome: { c.stop(); onExit() })
                }
            }
        }
    }
}

private struct LevelContent: View {
    @ObservedObject var c: LevelController
    let onExit: () -> Void
    @Environment(\.ui) private var ui
    @State private var pulse = false

    var body: some View {
        VStack(spacing: ui.s(ui.compactHeight ? 5 : 9)) {
            topBar
            hud
            board
            if let g = c.guide, c.phase == .building { CoachBubble(text: L10n.t(g)).transition(.opacity) }
            tray
            actionRow
        }
        .padding(.horizontal, ui.s(10))
        .padding(.vertical, ui.s(4))
        .animation(.easeInOut(duration: 0.2), value: c.guide)
    }

    private var topBar: some View {
        HStack(spacing: ui.s(10)) {
            RoundArtButton(sf: "chevron.left", size: 48) { c.stop(); onExit() }
            VStack(spacing: 0) {
                GameText(L10n.level(c.number), size: 22, color: Color(Palette.gold), title: true)
                if c.level.boss {
                    GameText(L10n.t("boss"), size: 13, color: Color(Palette.danger))
                } else if LevelPack.difficulty(c.number) == .hard {
                    GameText(L10n.t("hard"), size: 13, color: .orange)
                }
            }
            .frame(maxWidth: .infinity, minHeight: ui.s(48))
            .background(KitBackground(art: .wood))
            RoundArtButton(sf: "bolt.fill", size: 48) { c.fast.toggle() }
                .overlay(alignment: .bottomTrailing) {
                    GameText(c.fast ? "x2" : "x1", size: 12, color: c.fast ? Color(Palette.gold) : .white)
                }
        }
    }

    private var hud: some View {
        HStack(spacing: ui.s(10)) {
            DragonMeter(noise: c.noise, running: c.phase == .running)
            Spacer(minLength: 0)
            OrdersRow(orders: c.level.orders, delivered: c.delivered)
        }
        .kitPanel(.stone, padding: 10)
    }

    private var board: some View {
        SpriteView(scene: c.scene, options: [.allowsTransparency])
            .aspectRatio(CGFloat(c.level.w) / CGFloat(c.level.h), contentMode: .fit)
            .padding(ui.s(8))
            .background(KitBackground(art: .frame))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .layoutPriority(-1)
    }

    private var tray: some View {
        HStack(spacing: ui.s(8)) {
            ForEach(c.availableTypes, id: \.self) { t in
                PieceButton(type: t, count: c.count(t), selected: c.selected == t, enabled: c.phase == .building) {
                    c.selected = t
                    Haptics.shared.selection()
                }
            }
            BoosterButton(icon: "icon_add_belt", title: L10n.t("booster.extraBelt"),
                          count: GameStore.shared.state.boosters["extraBelt"] ?? 0) { c.boosterExtraBelt() }
                .disabled(c.phase != .building)
            Spacer(minLength: 0)
            VStack(spacing: ui.s(2)) {
                HStack(spacing: ui.s(1)) {
                    ForEach(0..<3, id: \.self) { _ in UIPic(name: "icon_star", fallback: "star.fill").frame(width: ui.s(16), height: ui.s(16)) }
                }
                GameText("≤ \(c.level.par)", size: 18)
            }
            .accessibilityLabel(L10n.t("par"))
        }
        .kitPanel(.stone, padding: 8)
        .id(c.revision)
    }

    private var actionRow: some View {
        HStack(spacing: ui.s(10)) {
            RoundArtButton(sf: "arrow.uturn.backward") { c.undo() }.disabled(c.phase != .building)
            RoundArtButton(sf: "lightbulb.fill") { c.hint() }.disabled(c.phase != .building)
            if c.phase == .running {
                ArtButton(title: L10n.t("stop"), art: .red, height: 58) { c.stop() }
            } else {
                ArtButton(title: L10n.t("run"), art: .green, icon: "icon_play", height: 58) { c.run() }
                    .disabled(c.phase != .building)
                    .scaleEffect(c.guide == "tut.run" && pulse ? 1.06 : 1)
                    .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: pulse)
                    .onAppear { pulse = true }
            }
        }
    }
}

// MARK: - pieces of UI

/// Full-bleed background picture, clipped to the screen so it never widens the layout.
struct CaveBackground: View {
    var name: String = "bg_cave"
    var dim: Double = 0

    var body: some View {
        GeometryReader { g in
            ZStack {
                if let img = SpriteBank.shared.image(name, group: "bg") {
                    Image(uiImage: img).resizable().scaledToFill()
                        .frame(width: g.size.width, height: g.size.height)
                        .clipped()
                } else {
                    LinearGradient(colors: [Color(red: 0.16, green: 0.10, blue: 0.09), Color(red: 0.07, green: 0.05, blue: 0.06)],
                                   startPoint: .top, endPoint: .bottom)
                }
                if dim > 0 { Color.black.opacity(dim) }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

/// Dimmed full screen with a centred adaptive card.
struct Popup<Content: View>: View {
    var onDismiss: (() -> Void)? = nil
    @ViewBuilder let content: () -> Content
    var body: some View {
        ZStack {
            Color.black.opacity(0.62).ignoresSafeArea()
                .onTapGesture { onDismiss?() }
            GeometryReader { g in
                let ui = UIScale.from(g.size)
                content()
                    .frame(width: min(ui.width - ui.s(36), ui.s(420)))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .environment(\.ui, ui)
            }
        }
        .transition(.opacity)
    }
}

/// Coach line for the first levels: the foreman imp says what to do next.
struct CoachBubble: View {
    let text: String
    @Environment(\.ui) private var ui
    var body: some View {
        HStack(spacing: ui.s(8)) {
            if let img = SpriteBank.shared.image("imp_foreman_master", group: "imps") {
                Image(uiImage: img).resizable().scaledToFit().frame(width: ui.s(46), height: ui.s(46))
            }
            Text(text)
                .font(.game(ui.s(15), .bold))
                .foregroundColor(Color(red: 0.30, green: 0.18, blue: 0.08))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .kitPanel(.parchment, padding: 10)
    }
}

/// Sleeping dragon and the waking meter (eyes).
struct DragonMeter: View {
    let noise: Int
    let running: Bool
    @State private var breathe = false
    @Environment(\.ui) private var ui

    var body: some View {
        HStack(spacing: ui.s(8)) {
            Group {
                if let img = SpriteBank.shared.image("dragon_1_master", group: "dragon") {
                    Image(uiImage: img).resizable().scaledToFit()
                        .colorMultiply(noise >= 2 ? Color(red: 1, green: 0.75, blue: 0.7) : .white)
                } else {
                    GameIcon(sf: "moon.zzz.fill", size: ui.s(26))
                }
            }
            .frame(width: ui.s(58), height: ui.s(50))
            .scaleEffect(breathe ? 1.05 : 0.97, anchor: .bottom)
            .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: breathe)
            .onAppear { breathe = true }
            HStack(spacing: ui.s(5)) {
                ForEach(0..<Rules.wakeLimit, id: \.self) { i in
                    let on = i < noise
                    Capsule()
                        .fill(on ? Color(Palette.danger) : Color.black.opacity(0.55))
                        .frame(width: ui.s(18), height: ui.s(10))
                        .overlay(Capsule().stroke(on ? Color.orange : Color.white.opacity(0.25), lineWidth: 1.5))
                        .shadow(color: on ? Color.red : .clear, radius: 4)
                        .scaleEffect(on ? 1.15 : 1)
                        .animation(.spring(response: 0.25, dampingFraction: 0.5), value: noise)
                }
            }
        }
    }
}

struct OrdersRow: View {
    let orders: [String: Int]
    let delivered: [String: Int]
    @Environment(\.ui) private var ui

    var body: some View {
        HStack(spacing: ui.s(6)) {
            ForEach(orders.keys.sorted(), id: \.self) { k in
                let have = delivered[k] ?? 0
                let need = orders[k] ?? 0
                VStack(spacing: 0) {
                    ItemIcon(id: k).frame(width: ui.s(34), height: ui.s(34))
                    GameText("\(min(have, need))/\(need)", size: 14, color: have >= need ? Color(Palette.good) : .white)
                        .monospacedDigit()
                }
                .frame(minWidth: ui.s(48))
                .padding(.vertical, ui.s(3))
                .background(KitBackground(art: .plate))
                .overlay(alignment: .topTrailing) {
                    if have >= need { UIPic(name: "badge_check", fallback: "checkmark.circle.fill").frame(width: ui.s(18), height: ui.s(18)) }
                }
            }
        }
    }
}

struct ItemIcon: View {
    let id: String
    var body: some View {
        if let img = SpriteBank.shared.image(id) {
            Image(uiImage: img).resizable().scaledToFit()
        } else {
            Circle().fill(Color(Palette.item(id)))
        }
    }
}

struct PieceButton: View {
    let type: PieceType
    let count: Int
    let selected: Bool
    let enabled: Bool
    let action: () -> Void
    @Environment(\.ui) private var ui

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                if let img = SpriteBank.shared.image(type == .belt ? "belt_straight" : "belt_" + type.rawValue, group: "belts") {
                    Image(uiImage: img).resizable().scaledToFit().frame(width: ui.s(38), height: ui.s(38))
                }
                GameText(L10n.t(type.rawValue), size: 11)
            }
            .frame(width: ui.s(70), height: ui.s(64))
            .background(KitBackground(art: selected ? .gold : .woodPressed))
            .overlay(alignment: .topTrailing) {
                NoticeBadge(text: "\(count)").offset(x: ui.s(6), y: ui.s(-6)).saturation(count > 0 ? 1 : 0)
            }
            .scaleEffect(selected ? 1.05 : 1)
        }
        .buttonStyle(PressableStyle())
        .disabled(!enabled || count == 0)
        .opacity(count == 0 ? 0.5 : 1)
    }
}

struct BoosterButton: View {
    let icon: String
    let title: String
    let count: Int
    let action: () -> Void
    @Environment(\.ui) private var ui
    var body: some View {
        Button(action: { Haptics.shared.tap(); action() }) {
            VStack(spacing: 0) {
                UIPic(name: icon, fallback: "plus.circle.fill").frame(width: ui.s(34), height: ui.s(34))
                GameText(title, size: 11)
            }
            .frame(width: ui.s(64), height: ui.s(64))
            .background(KitBackground(art: .woodPressed))
            .overlay(alignment: .topTrailing) {
                NoticeBadge(text: count > 0 ? "\(count)" : "+").offset(x: ui.s(6), y: ui.s(-6))
            }
        }
        .buttonStyle(PressableStyle())
    }
}

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// Win / lose card: parchment, real star and chest art, no system symbols.
struct ResultCard: View {
    let won: Bool
    let stars: Int
    let title: String
    let subtitle: String
    let primary: String
    let secondary: String?
    let onPrimary: () -> Void
    let onSecondary: () -> Void
    let onHome: () -> Void
    @State private var shown = 0
    @State private var glow = false
    @Environment(\.ui) private var ui

    var body: some View {
        VStack(spacing: ui.s(12)) {
            GameText(title, size: 30, color: won ? Color(Palette.gold) : Color(Palette.danger), title: true)
            Text(subtitle).font(.game(ui.s(16), .bold)).foregroundColor(Color(red: 0.30, green: 0.18, blue: 0.08))
                .multilineTextAlignment(.center)
            if won {
                HStack(alignment: .bottom, spacing: ui.s(4)) {
                    ForEach(0..<3, id: \.self) { i in
                        UIPic(name: "icon_star", fallback: "star.fill")
                            .frame(width: ui.s(i == 1 ? 76 : 60), height: ui.s(i == 1 ? 76 : 60))
                            .saturation(i < stars && i < shown ? 1 : 0)
                            .opacity(i < stars && i < shown ? 1 : 0.35)
                            .scaleEffect(i < shown ? 1 : 0.4)
                            .offset(y: i == 1 ? ui.s(-10) : 0)
                            .animation(.spring(response: 0.3, dampingFraction: 0.45), value: shown)
                    }
                }
                ZStack {
                    Circle().fill(RadialGradient(colors: [Color(Palette.gold).opacity(0.7), .clear], center: .center, startRadius: 0, endRadius: ui.s(80)))
                        .scaleEffect(glow ? 1.15 : 0.9)
                        .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: glow)
                    UIPic(name: "chest_gold_open", fallback: "shippingbox.fill").frame(height: ui.s(120))
                }
                .frame(height: ui.s(130))
            } else if let img = SpriteBank.shared.image("dragon_1_master", group: "dragon") {
                Image(uiImage: img).resizable().scaledToFit().frame(height: ui.s(130))
            }
            ArtButton(title: primary, art: .green, height: 60, action: onPrimary)
            if let s = secondary {
                ArtButton(title: s, art: won ? .wood : .gold, icon: won ? nil : "icon_sleep_potion", height: 50, action: onSecondary)
            }
            Button(action: onHome) {
                Text(L10n.t("map")).font(.game(ui.s(15), .bold)).foregroundColor(Color(red: 0.36, green: 0.22, blue: 0.10)).underline()
            }
        }
        .kitPanel(.parchment, padding: 22)
        .onAppear {
            glow = true
            for i in 1...3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25 * Double(i)) {
                    shown = i
                    if won && i <= stars { Haptics.shared.play(.starLand); Sound.shared.play(.star) }
                }
            }
        }
    }
}
