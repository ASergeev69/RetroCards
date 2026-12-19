import UIKit

// Оформление этого варианта игры: цвета, размеры, раскладка, подписи.
enum Palette {
    static let interfaceStyle: UIUserInterfaceStyle = .light
    static let gameTitle = "РЕТРО КАРТЫ"

    static let background = UIColor(red: 0.957, green: 0.914, blue: 0.847, alpha: 1.0)
    static let accent = UIColor(red: 0.420, green: 0.243, blue: 0.149, alpha: 1.0)

    static let cardBack = UIColor(red: 0.753, green: 0.337, blue: 0.184, alpha: 1.0)
    static let cardBackText = UIColor(red: 1.000, green: 0.973, blue: 0.925, alpha: 1.0)
    static let cardBackSymbol = "?"
    static let cardFace = UIColor(red: 1.000, green: 0.973, blue: 0.925, alpha: 1.0)
    static let cardFaceText = UIColor(red: 0.420, green: 0.243, blue: 0.149, alpha: 1.0)
    static let cardMatched = UIColor(red: 0.753, green: 0.337, blue: 0.184, alpha: 0.12)
    static let cardBorder = UIColor(red: 0.420, green: 0.243, blue: 0.149, alpha: 1.0)
    static let cardBorderWidth: CGFloat = 2.0
    static let cardCornerRadius: CGFloat = 4
    static let cardFontSize: CGFloat = 24

    static let columns = 5
    static let gap: CGFloat = 6
    static let cardsTop: CGFloat = 120
    static let cardsBottomInset: CGFloat = 70
    static let controlsAtBottom = false

    static let buttonText = UIColor(red: 0.420, green: 0.243, blue: 0.149, alpha: 1.0)
    static let buttonBackground = UIColor.clear
    static let buttonCornerRadius: CGFloat = 0
    static let buttonFont: UIFont = .monospacedSystemFont(ofSize: 16, weight: .bold)
    static let labelFont: UIFont = .monospacedSystemFont(ofSize: 18, weight: .bold)

    static let levels = [5, 10, 15]

    static let movesTitle = "ХОДЫ"
    static let pointsTitle = "ОЧКИ"
    static let restartTitle = "СБРОС"
    static let mixTitle = "МИКС"
    static let hintTitle = "СОВЕТ (-2)"
    static let playTitle = "ИГРАТЬ"
}
