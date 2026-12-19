import UIKit

// Карта в стиле игральной: значок в центре и в двух углах, на рубашке рамка и ромб.
final class RetroCardView: UIView {

    private let bigLabel = UILabel()
    private let cornerTop = UILabel()
    private let cornerBottom = UILabel()
    private let backFrame = UIView()
    private let backMark = UILabel()
    private let doneMark = UILabel()

    var symbol = "" {
        didSet {
            bigLabel.text = symbol
            cornerTop.text = symbol
            cornerBottom.text = symbol
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 6
        layer.borderWidth = 2
        layer.borderColor = RetroColors.ink.cgColor
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.35
        layer.shadowOffset = CGSize(width: 3, height: 3)
        layer.shadowRadius = 0

        bigLabel.textAlignment = .center
        bigLabel.adjustsFontSizeToFitWidth = true
        bigLabel.textColor = RetroColors.ink
        for corner in [cornerTop, cornerBottom] {
            corner.font = RetroFont.mono(11)
            corner.textColor = RetroColors.rust
            corner.textAlignment = .center
            corner.adjustsFontSizeToFitWidth = true
        }
        cornerBottom.transform = CGAffineTransform(rotationAngle: .pi)

        backFrame.layer.borderWidth = 2
        backFrame.layer.borderColor = RetroColors.paper.cgColor
        backFrame.layer.cornerRadius = 3
        backMark.text = "♦"
        backMark.textColor = RetroColors.paper
        backMark.textAlignment = .center
        doneMark.text = "✓"
        doneMark.font = .boldSystemFont(ofSize: 18)
        doneMark.textColor = RetroColors.stamp
        doneMark.textAlignment = .center

        let parts: [UIView] = [bigLabel, cornerTop, cornerBottom, backFrame, backMark, doneMark]
        parts.forEach { addSubview($0) }
        show(faceUp: false, done: false)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) не используется")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let side = min(bounds.width, bounds.height)
        bigLabel.frame = bounds.insetBy(dx: 8, dy: 8)
        bigLabel.font = .systemFont(ofSize: side * 0.45, weight: .black)
        cornerTop.frame = CGRect(x: 3, y: 3, width: 18, height: 16)
        cornerBottom.bounds = CGRect(x: 0, y: 0, width: 18, height: 16)
        cornerBottom.center = CGPoint(x: bounds.width - 12, y: bounds.height - 11)
        backFrame.frame = bounds.insetBy(dx: 6, dy: 6)
        backMark.frame = bounds
        backMark.font = .systemFont(ofSize: side * 0.4)
        doneMark.frame = CGRect(x: bounds.width - 24, y: 2, width: 22, height: 22)
    }

    func show(faceUp: Bool, done: Bool) {
        backgroundColor = faceUp ? RetroColors.paper : RetroColors.rust
        bigLabel.isHidden = !faceUp
        cornerTop.isHidden = !faceUp
        cornerBottom.isHidden = !faceUp
        backFrame.isHidden = faceUp
        backMark.isHidden = faceUp
        doneMark.isHidden = !done
        bigLabel.alpha = done ? 0.45 : 1
    }
}
