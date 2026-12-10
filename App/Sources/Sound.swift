import AVFoundation

/// Music loops and short effects (Resources/Audio, CC0 + one CC-BY jingle: see Audio/CREDITS.txt).
@MainActor
final class Sound {
    static let shared = Sound()
    enum Effect: String, CaseIterable { case click, place, rotate, remove, start, wrong, coin, anvil, star, win, growl }

    private var players: [Effect: [AVAudioPlayer]] = [:]
    private var music: AVAudioPlayer?
    private var musicName: String?

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        for e in Effect.allCases {
            guard let url = Bundle.main.url(forResource: e.rawValue, withExtension: "m4a") else { continue }
            players[e] = (0..<3).compactMap { _ in
                let p = try? AVAudioPlayer(contentsOf: url); p?.prepareToPlay(); return p
            }
        }
    }

    func play(_ e: Effect, volume: Float = 1) {
        guard AppSettings.soundOn, let pool = players[e] else { return }
        let p = pool.first(where: { !$0.isPlaying }) ?? pool[0]
        p.currentTime = 0
        p.volume = volume
        p.play()
    }

    /// "main" or "cave"; the same track keeps playing
    func music(_ name: String) {
        guard name != musicName else { return }
        musicName = name
        music?.stop()
        guard AppSettings.soundOn, let url = Bundle.main.url(forResource: "music_" + name, withExtension: "m4a"),
              let p = try? AVAudioPlayer(contentsOf: url) else { music = nil; return }
        p.numberOfLoops = -1
        p.volume = 0.35
        p.play()
        music = p
    }
}
