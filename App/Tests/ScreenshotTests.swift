//  Renders the main screens at three device sizes (small iPhone, big iPhone, iPad) so layout problems
//  (content wider than the screen, clipped text) show up on contact sheets. CI mode `screens` sets
//  TEST_RUNNER_SCREENSHOT_DIR; skipped otherwise.

import XCTest
import SwiftUI
import HoardCore
@testable import DontWakeTheDragon

@MainActor
final class ScreenshotTests: XCTestCase {

    struct Device { let name: String; let size: CGSize; let top: CGFloat; let bottom: CGFloat }
    static let devices = [
        Device(name: "se", size: CGSize(width: 375, height: 667), top: 20, bottom: 0),
        Device(name: "promax", size: CGSize(width: 440, height: 956), top: 62, bottom: 34),
        Device(name: "ipad", size: CGSize(width: 834, height: 1194), top: 24, bottom: 20),
    ]

    private static var window: UIWindow?

    private func seed() {
        let s = GameStore.shared
        if s.state.unlocked < 23 { for n in 1...22 { s.levelWon(n, stars: n % 4 == 0 ? 2 : 3) } }
        s.pendingRewards.removeAll()
    }

    private func levelWithPieces(_ n: Int, fraction: Double) -> LevelController {
        let c = LevelController(level: n)
        let sol = c.level.solution
        for p in sol.prefix(Int(Double(sol.count) * fraction)) {
            c.selected = p.t
            c.tap(p.cell)
            var k = 0
            while let d = c.session.placements[p.cell]?.dir, d != p.dir, k < 4 { c.tap(p.cell); k += 1 }
        }
        return c
    }

    private func screens() -> [(String, AnyView)] {
        var sample = Reward(gold: 1200, gems: 5)
        sample.cards = [Catalog.albums[0].items[0]]
        sample.boosters = ["extraBelt": 1]
        return [
            ("home", AnyView(HomeView(onPlay: { _ in }, onScreen: { _ in }))),
            ("map", AnyView(MapView(onBack: {}, onPick: { _ in }))),
            ("level1", AnyView(LevelView(controller: LevelController(level: 1)))),
            ("level14", AnyView(LevelView(controller: levelWithPieces(14, fraction: 0.7)))),
            ("level40", AnyView(LevelView(controller: levelWithPieces(40, fraction: 1)))),
            ("win", AnyView(ZStack {
                LevelView(controller: levelWithPieces(7, fraction: 1))
                Popup { ResultCard(won: true, stars: 3, title: L10n.t("won"), subtitle: L10n.level(7), primary: L10n.t("next"),
                                   secondary: L10n.t("retry"), onPrimary: {}, onSecondary: {}, onHome: {}) }
            })),
            ("lost", AnyView(ZStack {
                LevelView(controller: levelWithPieces(9, fraction: 0.5))
                Popup { ResultCard(won: false, stars: 0, title: L10n.t("lost.title"), subtitle: L10n.t("woke"), primary: L10n.t("retry"),
                                   secondary: "\(L10n.t("potion")) · 30", onPrimary: {}, onSecondary: {}, onHome: {}) }
            })),
            ("cave", AnyView(CaveView(onBack: {}))),
            ("album", AnyView(AlbumView(onBack: {}))),
            ("daily", AnyView(DailyView(onBack: {}))),
            ("reward", AnyView(ZStack { HomeView(onPlay: { _ in }, onScreen: { _ in }); RewardOverlay(reward: sample, onDone: {}) })),
            ("nolives", AnyView(ZStack { HomeView(onPlay: { _ in }, onScreen: { _ in }); NoLivesCard(onClose: {}) })),
        ]
    }

    func testRenderScreens() throws {
        guard let dir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !dir.isEmpty else {
            throw XCTSkip("SCREENSHOT_DIR not set")
        }
        try FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        seed()
        for d in Self.devices {
            for (name, view) in screens() {
                guard let img = snapshot(view, d), let data = img.jpegData(compressionQuality: 0.75) else { continue }
                try data.write(to: URL(fileURLWithPath: dir).appendingPathComponent("\(d.name)__\(name).jpg"))
            }
        }
    }

    private func snapshot(_ view: AnyView, _ d: Device) -> UIImage? {
        let frame = CGRect(origin: .zero, size: d.size)
        let window: UIWindow
        if let w = Self.window { window = w } else if let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first {
            window = UIWindow(windowScene: scene); Self.window = window
        } else { window = UIWindow(frame: frame); Self.window = window }
        window.frame = frame
        let root = view
            .safeAreaInset(edge: .top, spacing: 0) { Color.clear.frame(height: d.top) }
            .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: d.bottom) }
            .frame(width: d.size.width, height: d.size.height)
            .transaction { t in t.animation = nil; t.disablesAnimations = true }
        let host = UIHostingController(rootView: root)
        if #available(iOS 16.4, *) { host.safeAreaRegions = [] }
        host.view.frame = frame
        window.rootViewController = host
        window.isHidden = false
        host.view.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = d.size.width > 600 ? 1 : 1.5
        let img = UIGraphicsImageRenderer(size: d.size, format: fmt).image { ctx in
            if !host.view.drawHierarchy(in: frame, afterScreenUpdates: true) { host.view.layer.render(in: ctx.cgContext) }
        }
        window.rootViewController = nil
        return img
    }
}
