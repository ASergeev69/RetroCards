import Foundation

enum GameTheme: String, CaseIterable {
    case food = "Еда"
    case sport = "Спорт"
    case numbers = "Сумма 15"

    // В теме с числами парой считаются две карты с такой суммой
    static let targetSum = 15

    var emojis: [String] {
        switch self {
        case .food: return "🍕🍔🍟🌭🥐🥨🧀🍩🍪🎂🍫🍿🥞🧇🍰".map { String($0) }
        case .sport: return "⚽️🏀🏈⚾️🎾🏐🏉🎱🏓🏸🥊⛳️🏒🎯🏹".map { String($0) }
        case .numbers: return []
        }
    }
}
