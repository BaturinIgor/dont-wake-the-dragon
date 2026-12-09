import SwiftUI
import SpriteKit
import HoardCore

/// One puzzle level: orders and the dragon on top, the board in the middle, pieces and Start at the bottom.
struct LevelView: View {
    @StateObject private var c: LevelController
    let onExit: () -> Void
    let onNext: (Int) -> Void

    init(level: Int, onExit: @escaping () -> Void, onNext: @escaping (Int) -> Void) {
        _c = StateObject(wrappedValue: LevelController(level: level))
        self.onExit = onExit
        self.onNext = onNext
    }

    var body: some View {
        ZStack {
            CaveBackground()
            VStack(spacing: 10) {
                topBar
                DragonMeter(noise: c.noise, running: c.phase == .running)
                OrdersRow(orders: c.level.orders, delivered: c.delivered)
                SpriteView(scene: c.scene, options: [.allowsTransparency])
                    .aspectRatio(CGFloat(c.level.w) / CGFloat(c.level.h), contentMode: .fit)
                    .padding(.horizontal, 10)
                if c.number <= 2 && c.phase == .building {
                    Text(L10n.t(c.number == 1 ? "tip.place" : "tip.remove"))
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                Spacer(minLength: 0)
                tray
                actionRow
            }
            .padding(.vertical, 8)
            if case .won(let stars) = c.phase {
                ResultCard(won: true, stars: stars, title: L10n.t("won"),
                           primary: L10n.t("next"), secondary: L10n.t("retry"),
                           onPrimary: { onNext(c.number + 1) }, onSecondary: { c.backToBuilding() })
            } else if case .lost(let why) = c.phase {
                ResultCard(won: false, stars: 0, title: L10n.t(why == .dragonWoke ? "woke" : why == .outOfBreath ? "breath" : "orders"),
                           primary: L10n.t("retry"),
                           secondary: why == .dragonWoke ? "\(L10n.t("potion")) · \(GameStore.shared.meta.price("sleepPotion"))" : nil,
                           onPrimary: { c.backToBuilding() }, onSecondary: { c.boosterSleepPotion() })
            }
        }
    }

    private var topBar: some View {
        HStack {
            RoundIconButton(system: "chevron.left") { c.stop(); onExit() }
            Spacer()
            VStack(spacing: 2) {
                Text(L10n.level(c.number)).font(.system(size: 22, weight: .heavy, design: .rounded)).foregroundColor(.white)
                if c.level.boss {
                    Text(L10n.t("boss")).font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(Color(Palette.danger))
                } else if LevelPack.difficulty(c.number) == .hard {
                    Text(L10n.t("hard")).font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(.orange)
                }
            }
            Spacer()
            RoundIconButton(system: c.fast ? "hare.fill" : "tortoise.fill") { c.fast.toggle() }
        }
        .padding(.horizontal, 14)
    }

    private var tray: some View {
        HStack(spacing: 12) {
            ForEach(c.availableTypes, id: \.self) { t in
                PieceButton(type: t, count: c.count(t), selected: c.selected == t, enabled: c.phase == .building) {
                    c.selected = t
                    Haptics.shared.selection()
                }
            }
            Button(action: { c.boosterExtraBelt() }) {
                VStack(spacing: 2) {
                    Image(systemName: "plus.circle.fill").font(.system(size: 24, weight: .bold)).foregroundColor(Color(Palette.good))
                    Text(L10n.t("booster.extraBelt")).font(.system(size: 10, weight: .bold, design: .rounded)).foregroundColor(.white)
                    Text("\(GameStore.shared.state.boosters["extraBelt"] ?? 0)").font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(Palette.gold))
                }
                .frame(width: 64, height: 70)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color.black.opacity(0.35)))
            }
            .buttonStyle(PressableStyle())
            .disabled(c.phase != .building)
            Spacer()
            VStack(spacing: 0) {
                HStack(spacing: 3) {
                    ForEach(0..<3, id: \.self) { _ in
                        Image(systemName: "star.fill").font(.system(size: 11)).foregroundColor(Color(Palette.gold))
                    }
                }
                Text("≤ \(c.level.par)").font(.system(size: 18, weight: .heavy, design: .rounded)).foregroundColor(.white)
            }
            .accessibilityLabel(L10n.t("par"))
        }
        .padding(.horizontal, 16)
        .id(c.revision)
    }

    private var actionRow: some View {
        HStack(spacing: 12) {
            RoundIconButton(system: "arrow.uturn.backward") { c.undo() }.disabled(c.phase != .building)
            RoundIconButton(system: "lightbulb.fill") { c.hint() }.disabled(c.phase != .building)
            if c.phase == .running {
                BigButton(title: L10n.t("stop"), color: Color(Palette.danger)) { c.stop() }
            } else {
                BigButton(title: L10n.t("run"), color: Color(Palette.good)) { c.run() }
                    .disabled(c.phase != .building)
            }
        }
        .padding(.horizontal, 16)
    }
}

// MARK: - pieces of UI

struct CaveBackground: View {
    var body: some View {
        if let img = SpriteBank.shared.image("bg_cave", group: "bg") {
            Image(uiImage: img).resizable().scaledToFill().ignoresSafeArea()
        } else {
            LinearGradient(colors: [Color(red: 0.16, green: 0.10, blue: 0.09), Color(red: 0.07, green: 0.05, blue: 0.06)],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
        }
    }
}

/// Sleeping dragon and the waking meter (three eyes). Sprites replace the symbols when the art arrives.
struct DragonMeter: View {
    let noise: Int
    let running: Bool
    @State private var breathe = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                if let img = SpriteBank.shared.image(noise >= 2 ? "dragon_1_peek" : "dragon_1_master", group: "dragon") {
                    Image(uiImage: img).resizable().scaledToFit()
                } else {
                    Image(systemName: noise >= 2 ? "eye.fill" : "moon.zzz.fill")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(noise >= 2 ? Color(Palette.danger) : Color(Palette.gold))
                }
            }
            .frame(width: 64, height: 52)
            .scaleEffect(breathe ? 1.06 : 0.97)
            .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: breathe)
            .onAppear { breathe = true }
            HStack(spacing: 8) {
                ForEach(0..<Rules.wakeLimit, id: \.self) { i in
                    Circle()
                        .fill(i < noise ? Color(Palette.danger) : Color.white.opacity(0.15))
                        .frame(width: 16, height: 16)
                        .overlay(Circle().stroke(Color.black.opacity(0.5), lineWidth: 2))
                        .scaleEffect(i < noise ? 1.2 : 1)
                        .animation(.spring(response: 0.25, dampingFraction: 0.5), value: noise)
                }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 6)
        .background(Capsule().fill(Color.black.opacity(0.35)))
    }
}

struct OrdersRow: View {
    let orders: [String: Int]
    let delivered: [String: Int]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(orders.keys.sorted(), id: \.self) { k in
                let have = delivered[k] ?? 0
                let need = orders[k] ?? 0
                HStack(spacing: 6) {
                    ItemIcon(id: k).frame(width: 34, height: 34)
                    Text("\(min(have, need))/\(need)")
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundColor(have >= need ? Color(Palette.good) : .white)
                        .monospacedDigit()
                }
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background(Capsule().fill(Color.black.opacity(0.35)))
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

    var symbol: String {
        switch type {
        case .belt: return "arrow.up"
        case .splitter: return "arrow.triangle.branch"
        case .bridge: return "plus"
        }
    }

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 2) {
                    if let img = SpriteBank.shared.image("icon_" + type.rawValue, group: "ui") {
                        Image(uiImage: img).resizable().scaledToFit().frame(width: 40, height: 40)
                    } else {
                        Image(systemName: symbol).font(.system(size: 26, weight: .heavy)).foregroundColor(Color(Palette.arrow))
                            .frame(width: 40, height: 40)
                    }
                    Text(L10n.t(type.rawValue)).font(.system(size: 11, weight: .bold, design: .rounded)).foregroundColor(.white)
                }
                .frame(width: 74, height: 70)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color(Palette.beltPlaced)))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(selected ? Color(Palette.gold) : Color.black.opacity(0.4), lineWidth: selected ? 4 : 2))
                Text("\(count)")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .frame(minWidth: 26, minHeight: 26)
                    .background(Circle().fill(count > 0 ? Color(Palette.danger) : Color.gray))
                    .offset(x: 8, y: -8)
            }
        }
        .buttonStyle(PressableStyle())
        .disabled(!enabled || count == 0)
        .opacity(count == 0 ? 0.5 : 1)
    }
}

struct RoundIconButton: View {
    let system: String
    let action: () -> Void
    var body: some View {
        Button(action: { Haptics.shared.tap(); action() }) {
            Image(systemName: system)
                .font(.system(size: 20, weight: .heavy))
                .foregroundColor(.white)
                .frame(width: 52, height: 52)
                .background(Circle().fill(Color.black.opacity(0.4)))
                .overlay(Circle().stroke(Color.white.opacity(0.15), lineWidth: 2))
        }
        .buttonStyle(PressableStyle())
    }
}

struct BigButton: View {
    let title: String
    let color: Color
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.4), radius: 0, x: 0, y: 2)
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(RoundedRectangle(cornerRadius: 20).fill(color))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.black.opacity(0.35), lineWidth: 3))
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

struct ResultCard: View {
    let won: Bool
    let stars: Int
    let title: String
    let primary: String
    let secondary: String?
    let onPrimary: () -> Void
    let onSecondary: () -> Void
    @State private var shown = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 18) {
                Text(title).font(.system(size: 28, weight: .heavy, design: .rounded)).foregroundColor(.white)
                    .multilineTextAlignment(.center)
                if won {
                    HStack(spacing: 10) {
                        ForEach(0..<3, id: \.self) { i in
                            Image(systemName: "star.fill")
                                .font(.system(size: i == 1 ? 54 : 44, weight: .black))
                                .foregroundColor(i < stars && i < shown ? Color(Palette.gold) : Color.white.opacity(0.18))
                                .scaleEffect(i < shown ? 1 : 0.4)
                                .animation(.spring(response: 0.3, dampingFraction: 0.45), value: shown)
                        }
                    }
                }
                BigButton(title: primary, color: Color(won ? Palette.good : Palette.danger), action: onPrimary)
                if let s = secondary {
                    Button(s, action: onSecondary).font(.system(size: 17, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(24)
            .background(RoundedRectangle(cornerRadius: 28).fill(Color(red: 0.20, green: 0.14, blue: 0.12)))
            .overlay(RoundedRectangle(cornerRadius: 28).stroke(Color(Palette.gold).opacity(0.6), lineWidth: 3))
            .padding(32)
        }
        .onAppear {
            for i in 1...3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25 * Double(i)) {
                    shown = i
                    if i <= stars { Haptics.shared.play(.starLand) }
                }
            }
        }
    }
}
