import SwiftUI
import HoardCore

@main
struct DragonApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup { RootView() }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask { .portrait }
}

/// Home ↔ level. First launch goes straight into level 1 (no menu), as the concept's first 30 minutes say.
struct RootView: View {
    @ObservedObject private var progress = PuzzleProgress.shared
    @State private var playing: Int?
    @State private var showList = false

    var body: some View {
        ZStack {
            if let n = playing {
                LevelView(level: n, onExit: { playing = nil }, onNext: { next in
                    playing = nil
                    if next <= LevelPack.count {
                        DispatchQueue.main.async { playing = next }
                    }
                })
                .id(n)
                .transition(.opacity)
            } else {
                HomeView(onPlay: { playing = $0 }, onList: { showList = true })
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: playing)
        .sheet(isPresented: $showList) {
            LevelListView { n in showList = false; playing = n }
        }
        .onAppear {
            Haptics.shared.prepare()
            if progress.unlocked == 1 && progress.stars.isEmpty { playing = 1 }
        }
    }
}

struct HomeView: View {
    @ObservedObject private var progress = PuzzleProgress.shared
    let onPlay: (Int) -> Void
    let onList: () -> Void

    var body: some View {
        ZStack {
            CaveBackground()
            VStack(spacing: 18) {
                HStack {
                    Label("\(progress.totalStars)", systemImage: "star.fill")
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(Palette.gold))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Capsule().fill(Color.black.opacity(0.4)))
                    Spacer()
                }
                .padding(.horizontal, 16)
                Spacer()
                Text(L10n.t("title"))
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundColor(Color(Palette.gold))
                    .shadow(color: .black, radius: 0, x: 0, y: 3)
                    .multilineTextAlignment(.center)
                HoardPreview()
                    .frame(height: 260)
                Spacer()
                playButton
                Button(action: onList) {
                    Text(L10n.t("levels"))
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.horizontal, 22).padding(.vertical, 10)
                        .background(Capsule().fill(Color.black.opacity(0.35)))
                }
                .padding(.bottom, 24)
            }
            .padding(.top, 12)
        }
    }

    /// Big Play button coloured by difficulty: green normal, orange hard, red boss (Homescapes-style, as Igor asked for «Жуки»)
    private var playButton: some View {
        let n = progress.current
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
    @State private var breathe = false
    var body: some View {
        ZStack {
            if let img = SpriteBank.shared.image("dragon_1_master", group: "dragon") {
                Image(uiImage: img).resizable().scaledToFit()
                    .scaleEffect(breathe ? 1.03 : 0.98)
            } else {
                VStack(spacing: 6) {
                    Image(systemName: "moon.zzz.fill").font(.system(size: 64)).foregroundColor(Color(Palette.gold))
                    HStack(spacing: -10) {
                        ForEach(["coin_gold", "crown", "ingot_gold", "goblet", "coin_gold"], id: \.self) { ItemIcon(id: $0).frame(width: 64, height: 64) }
                    }
                }
                .scaleEffect(breathe ? 1.03 : 0.98)
            }
        }
        .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: breathe)
        .onAppear { breathe = true }
    }
}

struct LevelListView: View {
    @ObservedObject private var progress = PuzzleProgress.shared
    let onPick: (Int) -> Void
    private let cols = Array(repeating: GridItem(.flexible(), spacing: 10), count: 5)

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVGrid(columns: cols, spacing: 10) {
                    ForEach(1...LevelPack.count, id: \.self) { n in
                        let open = n <= progress.unlocked
                        Button(action: { if open { onPick(n) } }) {
                            VStack(spacing: 2) {
                                Text("\(n)").font(.system(size: 18, weight: .heavy, design: .rounded))
                                HStack(spacing: 1) {
                                    ForEach(0..<3, id: \.self) { i in
                                        Image(systemName: "star.fill").font(.system(size: 8))
                                            .foregroundColor(i < (progress.stars[n] ?? 0) ? Color(Palette.gold) : .white.opacity(0.2))
                                    }
                                }
                            }
                            .foregroundColor(open ? .white : .white.opacity(0.35))
                            .frame(maxWidth: .infinity, minHeight: 58)
                            .background(RoundedRectangle(cornerRadius: 14).fill(n % 10 == 0 ? Color(Palette.danger).opacity(open ? 0.8 : 0.3)
                                                                                   : Color(Palette.beltPlaced).opacity(open ? 1 : 0.5)))
                        }
                        .id(n)
                        .disabled(!open)
                    }
                }
                .padding(16)
            }
            .background(Color(Palette.caveDark).ignoresSafeArea())
            .onAppear { proxy.scrollTo(progress.current, anchor: .center) }
        }
    }
}
