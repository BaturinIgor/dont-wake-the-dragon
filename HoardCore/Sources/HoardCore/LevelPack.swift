import Foundation

/// The shipped levels (Resources/levels.json, made by tools/levelgen/gen.py).
public enum LevelPack {
    public static let all: [Level] = {
        guard let url = Bundle.module.url(forResource: "levels", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let levels = try? JSONDecoder().decode([Level].self, from: data) else {
            assertionFailure("levels.json missing or broken")
            return []
        }
        return levels
    }()

    public static var count: Int { all.count }

    /// 1-based level number
    public static func level(_ n: Int) -> Level? {
        guard n >= 1, n <= all.count else { return nil }
        return all[n - 1]
    }

    /// level difficulty for the Play button colour (green / yellow / red, as in the Bugs game)
    public enum Difficulty: String { case normal, hard, boss }

    public static func difficulty(_ n: Int) -> Difficulty {
        if n % 10 == 0 { return .boss }
        if n % 5 == 0 { return .hard }
        return .normal
    }
}
