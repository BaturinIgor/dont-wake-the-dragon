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
        "tut.first": ("The dragon's gold must reach the hoard. Tap the glowing cell to lay a belt.", "Золото должно доехать до горы дракона. Нажми на светящуюся клетку — положишь ленту."),
        "tut.place": ("Next piece: tap the glowing cell.", "Следующая лента: нажми на светящуюся клетку."),
        "tut.rotate": ("Tap the belt again to turn it like the hint.", "Нажми на ленту ещё раз, чтобы повернуть её как на подсказке."),
        "tut.wrong": ("Hold that piece to take it away.", "Удерживай этот кусок, чтобы убрать его."),
        "tut.run": ("All set! Press Start and watch the treasure roll.", "Готово! Жми «Запуск» и смотри, как поедут сокровища."),
        "pieces": ("Pieces", "Детали"),
        "lost.title": ("Oops!", "Ой!"),
        "map": ("Map", "Карта"),
        "earlier": ("Earlier", "Раньше"),
        "later": ("Later", "Дальше"),
        "tip.place": ("Tap a free cell to lay a belt. Tap it again to turn it.", "Тапни по свободной клетке, чтобы положить ленту. Тапни ещё раз, чтобы повернуть."),
        "tip.remove": ("Hold a piece to pick it up. Drag it to move.", "Удерживай кусок, чтобы убрать. Тащи, чтобы переложить."),
        "par": ("Pieces for 3 stars", "Кусков на 3 звезды"),
        "speed": ("Speed", "Скорость"),
        "potion": ("Sleep potion", "Сонное зелье"),
        "cave": ("Cave", "Пещера"),
        "album": ("Album", "Альбом"),
        "daily": ("Daily", "Ежедневно"),
        "collect": ("Collect", "Забрать"),
        "collect2": ("x2 for a video", "x2 за ролик"),
        "upgrade": ("Upgrade", "Улучшить"),
        "locked.at": ("Opens at level", "Откроется на уровне"),
        "perhour": ("/h", "/ч"),
        "ws.mine": ("Mine", "Рудник"),
        "ws.smelter": ("Smelter", "Плавильня"),
        "ws.forge": ("Forge", "Кузня"),
        "ws.jewelry": ("Jewelry", "Ювелирная"),
        "ws.treasury": ("Treasury", "Сокровищница"),
        "dragon.1": ("Baby dragon", "Дракончик"),
        "dragon.2": ("Young dragon", "Юный дракон"),
        "dragon.3": ("Adult dragon", "Взрослый дракон"),
        "dragon.4": ("Ancient dragon", "Древний дракон"),
        "prestige": ("Great Melt", "Великая переплавка"),
        "prestige.info": ("Melt the cave down: workshops back to level 1, runes stay forever (+10% income each).", "Переплавить пещеру: цеха вернутся на 1 уровень, руны останутся навсегда (+10% дохода каждая)."),
        "runes": ("Runes", "Руны"),
        "login": ("Daily gift", "Подарок дня"),
        "claim": ("Claim", "Забрать"),
        "quests": ("Tasks", "Задания"),
        "ladder": ("Video ladder", "Лесенка роликов"),
        "watch": ("Watch a video", "Смотреть ролик"),
        "q.winLevels": ("Win levels", "Пройди уровни"),
        "q.threeStars": ("Get 3 stars", "Получи 3 звезды"),
        "q.collectCave": ("Collect the cave", "Собери золото в пещере"),
        "q.upgradeWorkshop": ("Upgrade workshops", "Улучши цеха"),
        "q.openChest": ("Open a chest", "Открой сундук"),
        "q.watchAd": ("Watch videos", "Посмотри ролики"),
        "reward": ("Reward!", "Награда!"),
        "ok": ("Great!", "Отлично!"),
        "nolives": ("No lives left", "Жизни кончились"),
        "refill": ("Refill", "Восполнить"),
        "wait": ("Next life in", "Следующая жизнь через"),
        "album.done": ("Album complete!", "Альбом собран!"),
        "sparkles": ("Sparkles", "Блёстки"),
        "booster.extraBelt": ("+1 belt", "+1 лента"),
        "booster.sleepPotion": ("Sleep potion", "Сонное зелье"),
        "booster.hint": ("Hint", "Подсказка"),
    ]
}
