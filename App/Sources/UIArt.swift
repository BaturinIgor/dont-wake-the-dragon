import SwiftUI
import UIKit

// MARK: - adaptive sizing (every iPhone and iPad)

/// One unit for the whole UI. Content is laid out for a 393-pt wide phone and scaled to the real column:
/// small phones shrink a little, big phones and iPads grow, and on iPad the column stops at `maxColumn`
/// so nothing stretches across a 13" screen.
struct UIScale: Equatable {
    var k: CGFloat = 1
    var width: CGFloat = 393
    var height: CGFloat = 852
    func s(_ v: CGFloat) -> CGFloat { (v * k).rounded() }
    /// short screens (iPhone SE, mini) squeeze vertical gaps
    var compactHeight: Bool { height < 740 }

    static let maxColumn: CGFloat = 620

    static func from(_ size: CGSize) -> UIScale {
        let col = min(size.width, maxColumn)
        // height-limited on wide/short screens (iPad landscape-like ratios, SE)
        let byW = col / 393, byH = size.height / 800
        let k = max(0.82, min(1.45, min(byW, byH * 1.08)))
        return UIScale(k: k, width: col, height: size.height)
    }
}

private struct UIScaleKey: EnvironmentKey { static let defaultValue = UIScale() }
extension EnvironmentValues {
    var ui: UIScale {
        get { self[UIScaleKey.self] }
        set { self[UIScaleKey.self] = newValue }
    }
}

/// Wraps a screen: full-bleed background, content in a centred column with the shared scale.
struct AdaptiveScreen<Content: View>: View {
    var background: String = "bg_cave"
    var dim: Double = 0
    @ViewBuilder let content: () -> Content

    var body: some View {
        GeometryReader { g in
            let ui = UIScale.from(g.size)
            ZStack {
                CaveBackground(name: background, dim: dim)
                content()
                    .frame(width: ui.width)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .environment(\.ui, ui)
        }
    }
}

// MARK: - fonts

extension Font {
    /// buttons, numbers, body: Rubik Black (OFL), falls back to SF Rounded
    static func game(_ size: CGFloat, _ weight: Font.Weight = .heavy) -> Font {
        UIFont(name: "RubikBlack-Regular", size: size) != nil ? .custom("RubikBlack-Regular", size: size)
            : .system(size: size, weight: weight, design: .rounded)
    }
    /// titles: Ruslan Display (fairy-tale display face, OFL)
    static func title(_ size: CGFloat) -> Font {
        UIFont(name: "RuslanDisplay", size: size) != nil ? .custom("RuslanDisplay", size: size)
            : .system(size: size, weight: .black, design: .rounded)
    }
}

/// Text with the dark outline every label in the art has.
struct GameText: View {
    let text: String
    var size: CGFloat = 18
    var color: Color = .white
    var weight: Font.Weight = .heavy
    var title = false
    @Environment(\.ui) private var ui

    init(_ text: String, size: CGFloat = 18, color: Color = .white, weight: Font.Weight = .heavy, title: Bool = false) {
        self.text = text; self.size = size; self.color = color; self.weight = weight; self.title = title
    }

    var body: some View {
        Text(text)
            .font(title ? .title(ui.s(size)) : .game(ui.s(size), weight))
            .foregroundColor(color)
            .shadow(color: .black.opacity(0.85), radius: 0, x: 0, y: max(1, ui.s(size) / 12))
            .shadow(color: .black.opacity(0.6), radius: 1.2)
            .lineLimit(2)
            .minimumScaleFactor(0.6)
    }
}

// MARK: - 9-slice art from the Gemini UI kit

enum KitArt: String {
    case wood = "btn_wood", woodPressed = "btn_wood_pressed", frame = "panel_frame"
    case green = "btn_green", red = "btn_red", gold = "btn_gold", round = "btn_round"
    case parchment = "panel_parchment", stone = "panel_stone", plate = "plate"
    case barEmpty = "bar_empty", barFull = "bar_full", close = "btn_close"
    case tabOn = "tab_active", tabOff = "tab_inactive"

    /// pixel size of the iron corners, the part that must not stretch
    var capPx: CGFloat {
        switch self {
        case .stone, .parchment: return 46
        case .barEmpty, .barFull: return 34
        case .frame: return 40
        default: return 30
        }
    }
    /// how many art pixels make one point (bigger = smaller corners on screen)
    var density: CGFloat {
        switch self {
        case .stone, .parchment, .frame: return 2.4
        case .barEmpty, .barFull: return 3.4
        default: return 2.6
        }
    }
}

extension SpriteBank {
    /// UI kit image at a given point density, cached.
    func kit(_ art: KitArt) -> UIImage? {
        let key = "kit/" + art.rawValue
        if let i = kitCache[key] { return i }
        guard let base = image(art.rawValue, group: "ui"), let cg = base.cgImage else { return nil }
        let img = UIImage(cgImage: cg, scale: art.density, orientation: .up)
        kitCache[key] = img
        return img
    }
}

/// Stretchable kit picture; falls back to a plain rounded rectangle.
struct KitBackground: View {
    let art: KitArt
    var fallback: Color = Color(red: 0.25, green: 0.18, blue: 0.13)

    var body: some View {
        if let img = SpriteBank.shared.kit(art) {
            let c = art.capPx / art.density
            Image(uiImage: img)
                .resizable(capInsets: EdgeInsets(top: c, leading: c, bottom: c, trailing: c), resizingMode: .stretch)
                .interpolation(.medium)
        } else {
            RoundedRectangle(cornerRadius: 16).fill(fallback)
        }
    }
}

extension View {
    func kitPanel(_ art: KitArt = .stone, padding: CGFloat = 14) -> some View {
        modifier(KitPanelModifier(art: art, pad: padding))
    }
}

private struct KitPanelModifier: ViewModifier {
    let art: KitArt
    let pad: CGFloat
    @Environment(\.ui) private var ui
    func body(content: Content) -> some View {
        content
            .padding(ui.s(pad))
            .background(KitBackground(art: art))
    }
}

/// Big game button on the kit plates (green / red / gold / wood).
struct ArtButton: View {
    let title: String
    var subtitle: String? = nil
    var art: KitArt = .green
    var icon: String? = nil          // ui icon name (icon_video …)
    var height: CGFloat = 60
    let action: () -> Void
    @Environment(\.ui) private var ui
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        Button(action: { Haptics.shared.tap(); Sound.shared.play(.click); action() }) {
            HStack(spacing: ui.s(8)) {
                if let i = icon, let img = SpriteBank.shared.image(i, group: "ui") {
                    Image(uiImage: img).resizable().scaledToFit().frame(height: ui.s(height * 0.55))
                }
                VStack(spacing: 0) {
                    GameText(title, size: height * 0.36)
                    if let s = subtitle { GameText(s, size: height * 0.22, color: .white.opacity(0.9), weight: .bold) }
                }
            }
            .padding(.horizontal, ui.s(18))
            .frame(maxWidth: .infinity, minHeight: ui.s(height))
            .background(KitBackground(art: art))
            .saturation(enabled ? 1 : 0.2)
            .opacity(enabled ? 1 : 0.7)
        }
        .buttonStyle(PressableStyle())
    }
}

/// Round wooden button with an icon (back, undo, hint, settings…).
struct RoundArtButton: View {
    let sf: String
    var size: CGFloat = 54
    let action: () -> Void
    @Environment(\.ui) private var ui

    var body: some View {
        Button(action: { Haptics.shared.tap(); Sound.shared.play(.click); action() }) {
            ZStack {
                if let img = SpriteBank.shared.image(KitArt.round.rawValue, group: "ui") {
                    Image(uiImage: img).resizable().scaledToFit()
                } else {
                    Circle().fill(Color.black.opacity(0.45))
                }
                GameIcon(sf: sf, size: ui.s(size * 0.36)).foregroundColor(.white)
                    .shadow(color: .black.opacity(0.7), radius: 0, x: 0, y: 1.5)
            }
            .frame(width: ui.s(size), height: ui.s(size))
        }
        .buttonStyle(PressableStyle())
    }
}

/// Counter plate: icon + number (gold, gems, lives…).
struct CounterPlate: View {
    let icon: String
    let text: String
    var onPlus: (() -> Void)? = nil
    @Environment(\.ui) private var ui

    var body: some View {
        HStack(spacing: ui.s(4)) {
            if let img = SpriteBank.shared.image(icon, group: "ui") {
                Image(uiImage: img).resizable().scaledToFit().frame(width: ui.s(30), height: ui.s(30))
                    .offset(x: ui.s(-6))
            }
            GameText(text, size: 16).monospacedDigit().lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.leading, ui.s(4)).padding(.trailing, ui.s(10))
        .frame(height: ui.s(38))
        .frame(maxWidth: .infinity)
        .background(KitBackground(art: .plate))
    }
}

/// Gold progress bar on the kit art.
struct ArtBar: View {
    let value: Double   // 0…1
    @Environment(\.ui) private var ui
    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                KitBackground(art: .barEmpty)
                KitBackground(art: .barFull)
                    .frame(width: max(ui.s(18), g.size.width * CGFloat(min(1, max(0, value)))))
                    .opacity(value > 0 ? 1 : 0)
            }
        }
        .frame(height: ui.s(20))
    }
}

/// Red notification dot / number badge from the badge sheet.
struct NoticeBadge: View {
    var text: String? = nil
    @Environment(\.ui) private var ui
    var body: some View {
        ZStack {
            if let img = SpriteBank.shared.image(text == nil ? "badge_dot" : "badge_number", group: "ui") {
                Image(uiImage: img).resizable().scaledToFit()
            } else {
                Circle().fill(Color(Palette.danger))
            }
            if let t = text {
                Text(t).font(.game(ui.s(11), .black)).foregroundColor(Color(Palette.danger)).minimumScaleFactor(0.5).padding(ui.s(5))
            }
        }
        .frame(width: ui.s(text == nil ? 18 : 28), height: ui.s(text == nil ? 18 : 28))
    }
}

/// Picture from the ui group, with an SF fallback.
struct UIPic: View {
    let name: String
    var fallback: String = "questionmark"
    var body: some View {
        if let img = SpriteBank.shared.image(name, group: "ui") {
            Image(uiImage: img).resizable().scaledToFit()
        } else {
            Image(systemName: fallback).resizable().scaledToFit().foregroundColor(.white)
        }
    }
}

/// Screen title on a wooden plank with a back button.
struct ScreenHeader: View {
    let title: String
    let onBack: () -> Void
    @Environment(\.ui) private var ui
    var body: some View {
        HStack(spacing: ui.s(10)) {
            RoundArtButton(sf: "chevron.left", action: onBack)
            GameText(title, size: 24, color: Color(Palette.gold), title: true)
                .frame(maxWidth: .infinity, minHeight: ui.s(50))
                .background(KitBackground(art: .wood))
            Color.clear.frame(width: ui.s(54), height: ui.s(54))
        }
        .padding(.horizontal, ui.s(12))
    }
}
