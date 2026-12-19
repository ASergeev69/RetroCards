import UIKit

enum RetroColors {
    static let background = UIColor(red: 0.96, green: 0.91, blue: 0.85, alpha: 1)
    static let ink = UIColor(red: 0.23, green: 0.16, blue: 0.12, alpha: 1)
    static let rust = UIColor(red: 0.71, green: 0.27, blue: 0.17, alpha: 1)
    static let paper = UIColor(red: 1.0, green: 0.97, blue: 0.93, alpha: 1)
    static let felt = UIColor(red: 0.18, green: 0.36, blue: 0.27, alpha: 1)
    static let wood = UIColor(red: 0.45, green: 0.28, blue: 0.16, alpha: 1)
    static let terminal = UIColor(red: 0.55, green: 0.90, blue: 0.55, alpha: 1)
    static let stamp = UIColor(red: 0.18, green: 0.49, blue: 0.20, alpha: 1)
}

enum RetroFont {
    static func mono(_ size: CGFloat) -> UIFont {
        return .monospacedSystemFont(ofSize: size, weight: .bold)
    }

    static func typewriter(_ size: CGFloat) -> UIFont {
        return UIFont(name: "AmericanTypewriter-Bold", size: size) ?? .boldSystemFont(ofSize: size)
    }
}
