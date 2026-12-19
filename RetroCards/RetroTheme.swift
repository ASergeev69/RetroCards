import Foundation

enum RetroTheme: Int, CaseIterable {
    case food
    case sport
    case sum15

    var title: String {
        switch self {
        case .food: return "Еда"
        case .sport: return "Спорт"
        case .sum15: return "Сумма 15"
        }
    }

    func makeDeck(pairs: Int) -> [Pick] {
        switch self {
        case .food, .sport:
            let all = self == .food ? "🍕🍔🍟🌭🥐🥨🧀🍩🍪🎂🍫🍿" : "⚽️🏀🏈⚾️🎾🏐🏉🎱🏓🏸🥊🎯"
            let symbols = all.map { String($0) }.shuffled()
            return (0..<pairs).flatMap { i -> [Pick] in
                [Pick(symbol: symbols[i], key: i), Pick(symbol: symbols[i], key: i)]
            }
        case .sum15:
            // ключ карты — её число; пара — две карты с суммой 15
            return (0..<pairs).flatMap { i -> [Pick] in
                let first = 6 + i % 4
                return [Pick(symbol: "\(first)", key: first), Pick(symbol: "\(15 - first)", key: 15 - first)]
            }
        }
    }

    func matches(_ a: Pick, _ b: Pick) -> Bool {
        switch self {
        case .sum15: return a.key + b.key == 15
        default: return a.key == b.key
        }
    }
}
