import Foundation
import SwiftUI
import HoardCore

/// Settings toggles (Haptics reads vibration).
enum AppSettings {
    static var vibrationOn: Bool {
        get { UserDefaults.standard.object(forKey: "set.vibration") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "set.vibration") }
    }
    static var soundOn: Bool {
        get { UserDefaults.standard.object(forKey: "set.sound") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "set.sound") }
    }
}

/// Puzzle progress. The full player state (hoard, workshops, albums, economy) comes with the meta step.
@MainActor
final class PuzzleProgress: ObservableObject {
    static let shared = PuzzleProgress()

    @Published private(set) var unlocked: Int
    @Published private(set) var stars: [Int: Int]

    private let d = UserDefaults.standard

    init() {
        unlocked = max(1, d.integer(forKey: "prog.unlocked"))
        let raw = d.dictionary(forKey: "prog.stars") as? [String: Int] ?? [:]
        stars = Dictionary(uniqueKeysWithValues: raw.compactMap { k, v in Int(k).map { ($0, v) } })
    }

    var totalStars: Int { stars.values.reduce(0, +) }

    /// next level to play (the Play button)
    var current: Int { min(unlocked, LevelPack.count) }

    func complete(level n: Int, stars s: Int) {
        stars[n] = max(stars[n] ?? 0, s)
        if n >= unlocked { unlocked = min(n + 1, LevelPack.count) }
        d.set(unlocked, forKey: "prog.unlocked")
        d.set(Dictionary(uniqueKeysWithValues: stars.map { (String($0.key), $0.value) }), forKey: "prog.stars")
    }

    #if DEBUG
    func debugUnlockAll() { unlocked = LevelPack.count; d.set(unlocked, forKey: "prog.unlocked") }
    #endif
}

/// Tiny two-language table until the 20-language string catalog is added (as in «Жуки»).
enum L10n {
    private static let ru = Locale.preferredLanguages.first?.hasPrefix("ru") ?? false

    static func t(_ key: String) -> String {
        (ru ? table[key]?.1 : table[key]?.0) ?? key
    }

    static func level(_ n: Int) -> String { ru ? "Уровень \(n)" : "Level \(n)" }

    private static let table: [String: (String, String)] = [
        "title": ("Don't Wake the Dragon!", "Не буди дракона!"),
        "play": ("Play", "Играть"),
        "run": ("Start", "Запуск"),
        "stop": ("Stop", "Стоп"),
        "undo": ("Undo", "Отмена"),
        "hint": ("Hint", "Подсказка"),
        "clear": ("Clear", "Убрать всё"),
        "next": ("Next", "Дальше"),
        "retry": ("Try again", "Ещё раз"),
        "levels": ("Levels", "Уровни"),
        "won": ("The hoard grows!", "Гора растёт!"),
        "woke": ("The dragon woke up!", "Дракон проснулся!"),
        "breath": ("The dragon breathed out!", "Дракон выдохнул!"),
        "orders": ("Not everything was delivered", "Заказ не собран"),
        "belt": ("Belt", "Лента"),
        "splitter": ("Splitter", "Разветвитель"),
        "bridge": ("Bridge", "Мост"),
        "boss": ("Boss order", "Боссовый заказ"),
        "hard": ("Hard", "Сложный"),
        "tip.place": ("Tap a free cell to lay a belt. Tap it again to turn it.", "Тапни по свободной клетке, чтобы положить ленту. Тапни ещё раз, чтобы повернуть."),
        "tip.remove": ("Hold a piece to pick it up. Drag it to move.", "Удерживай кусок, чтобы убрать. Тащи, чтобы переложить."),
        "par": ("Pieces for 3 stars", "Кусков на 3 звезды"),
        "speed": ("Speed", "Скорость"),
        "potion": ("Sleep potion", "Сонное зелье"),
    ]
}
