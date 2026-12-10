import SpriteKit
import UIKit

/// Loads art from the `Sprites` folder in the bundle (cut from Igor's Gemini sheets by art/tools).
/// Every lookup is cached; a missing picture returns nil and the caller draws a fallback shape.
@MainActor
final class SpriteBank {
    static let shared = SpriteBank()

    private var textures: [String: SKTexture] = [:]
    private var images: [String: UIImage] = [:]
    private var missing: Set<String> = []
    var kitCache: [String: UIImage] = [:]
    private let root: URL? = Bundle.main.resourceURL?.appendingPathComponent("Sprites", isDirectory: true)

    /// `group` is a sub-folder: items, stations, belts, dragon, imps, ui
    func image(_ name: String, group: String = "items") -> UIImage? {
        let key = group + "/" + name
        if let i = images[key] { return i }
        if missing.contains(key) { return nil }
        guard let url = root?.appendingPathComponent(group).appendingPathComponent(name + ".png"),
              let img = UIImage(contentsOfFile: url.path) else {
            missing.insert(key)
            return nil
        }
        images[key] = img
        return img
    }

    func texture(_ name: String, group: String = "items") -> SKTexture? {
        let key = group + "/" + name
        if let t = textures[key] { return t }
        guard let img = image(name, group: group) else { return nil }
        let t = SKTexture(image: img)
        t.filteringMode = .linear
        textures[key] = t
        return t
    }
}

/// Colours used where art is not there yet, and for UI.
enum Palette {
    static let caveDark = UIColor(red: 0.13, green: 0.10, blue: 0.11, alpha: 1)
    static let floorA = UIColor(red: 0.27, green: 0.23, blue: 0.22, alpha: 1)
    static let floorB = UIColor(red: 0.24, green: 0.20, blue: 0.19, alpha: 1)
    static let rock = UIColor(red: 0.42, green: 0.40, blue: 0.41, alpha: 1)
    static let lava = UIColor(red: 1.00, green: 0.42, blue: 0.10, alpha: 1)
    static let beltFixed = UIColor(red: 0.20, green: 0.20, blue: 0.23, alpha: 1)
    static let beltPlaced = UIColor(red: 0.28, green: 0.28, blue: 0.33, alpha: 1)
    static let rail = UIColor(red: 0.62, green: 0.56, blue: 0.48, alpha: 1)
    static let arrow = UIColor(red: 1.00, green: 0.80, blue: 0.30, alpha: 1)
    static let gold = UIColor(red: 1.00, green: 0.78, blue: 0.22, alpha: 1)
    static let danger = UIColor(red: 0.95, green: 0.25, blue: 0.20, alpha: 1)
    static let good = UIColor(red: 0.35, green: 0.85, blue: 0.40, alpha: 1)

    static func station(_ kind: String) -> UIColor {
        switch kind {
        case "source": return UIColor(red: 0.45, green: 0.32, blue: 0.20, alpha: 1)
        case "furnace": return UIColor(red: 0.60, green: 0.22, blue: 0.12, alpha: 1)
        case "anvil": return UIColor(red: 0.35, green: 0.37, blue: 0.42, alpha: 1)
        case "jeweler": return UIColor(red: 0.25, green: 0.40, blue: 0.55, alpha: 1)
        case "mixer": return UIColor(red: 0.25, green: 0.50, blue: 0.30, alpha: 1)
        case "hoard": return UIColor(red: 0.75, green: 0.58, blue: 0.10, alpha: 1)
        case "chest": return UIColor(red: 0.50, green: 0.32, blue: 0.15, alpha: 1)
        default: return UIColor(red: 0.30, green: 0.30, blue: 0.30, alpha: 1)
        }
    }

    /// fallback colour of an item without a sprite
    static func item(_ id: String) -> UIColor {
        if id.contains("gold") { return gold }
        if id.contains("silver") || id.contains("iron") { return UIColor(white: 0.78, alpha: 1) }
        if id.contains("copper") { return UIColor(red: 0.85, green: 0.45, blue: 0.25, alpha: 1) }
        if id.contains("ruby") { return UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1) }
        if id.contains("sapphire") { return UIColor(red: 0.15, green: 0.35, blue: 0.90, alpha: 1) }
        if id.contains("emerald") { return UIColor(red: 0.10, green: 0.75, blue: 0.30, alpha: 1) }
        if id == "coal" { return UIColor(white: 0.12, alpha: 1) }
        return UIColor(red: 0.90, green: 0.70, blue: 0.40, alpha: 1)
    }
}

/// Station sprites by kind (names match the «Сохрани как» file names of the Gemini prompts).
enum StationArt {
    static func name(_ kind: String) -> String {
        switch kind {
        case "source": return "st_minecart"
        case "furnace": return "st_furnace"
        case "anvil": return "st_anvil"
        case "jeweler": return "st_jeweler"
        case "mixer": return "st_mixer"
        case "coinpress": return "st_coinpress"
        case "polisher": return "st_polisher"
        case "hoard": return "st_hoard_2"
        case "chest": return "st_chest"
        case "portal": return "st_portal"
        default: return "st_" + kind
        }
    }
}

import SwiftUI

/// Gemini UI icon for an SF Symbol name used in the code; falls back to the symbol itself.
struct GameIcon: View {
    let sf: String
    let size: CGFloat

    static let map: [String: String] = [
        "circle.fill": "icon_gold", "diamond.fill": "icon_gem", "heart.fill": "icon_heart",
        "star.fill": "icon_star", "gift.fill": "icon_gift", "book.closed.fill": "icon_album",
        "calendar": "icon_gift", "square.grid.3x3.fill": "icon_map", "mountain.2.fill": "icon_shop",
        "arrow.uturn.backward": "icon_undo", "lightbulb.fill": "icon_hint", "plus.circle.fill": "icon_add_belt",
        "hammer.fill": "icon_shop", "gearshape.fill": "icon_settings", "play.fill": "icon_play",
        "pause.fill": "icon_pause", "play.rectangle.fill": "icon_video", "moon.zzz.fill": "icon_sleep_potion",
        "shippingbox.fill": "icon_chest_key", "trophy.fill": "icon_trophy", "bolt.fill": "icon_energy",
        "clock.fill": "icon_clock", "flame.fill": "icon_streak", "crown.fill": "icon_vip",
    ]

    var body: some View {
        if let n = Self.map[sf], let img = SpriteBank.shared.image(n, group: "ui") {
            Image(uiImage: img).resizable().interpolation(.medium).scaledToFit()
                .frame(width: size * 1.35, height: size * 1.35)
        } else {
            Image(systemName: sf).font(.system(size: size, weight: .bold))
        }
    }
}
