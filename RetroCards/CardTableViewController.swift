import UIKit

// Один экран «карточный стол»: настройки сверху, стол с картами, счёт и журнал внизу.
// Раскладка считается вручную во viewDidLayoutSubviews, поэтому работает и при повороте.
final class CardTableViewController: UIViewController {

    private var theme: RetroTheme = .food
    private var pairs = 6
    private var game: RetroGame!
    private var cardViews: [RetroCardView] = []
    private var winStamp: UILabel?

    private let titleLabel = UILabel()
    private let themeControl = UISegmentedControl(items: RetroTheme.allCases.map { $0.title.uppercased() })
    private let pairsLabel = UILabel()
    private let pairsStepper = UIStepper()
    private let board = UIView()
    private let scoreLabel = UILabel()
    private let recordLabel = UILabel()
    private let logLabel = UILabel()
    private let peekButton = UIButton(type: .system)
    private let restartButton = UIButton(type: .system)

    // лёгкий наклон каждой карты, как будто их разложили руками
    private let tilts: [CGFloat] = [-0.04, 0.03, -0.015, 0.045, 0.0, -0.03, 0.02]

    private var recordKey: String { return "retro.record.\(theme.rawValue).\(pairs)" }
    private var record: Int { return UserDefaults.standard.integer(forKey: recordKey) }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = RetroColors.background

        titleLabel.text = "РЕТРО КАРТЫ"
        titleLabel.font = RetroFont.typewriter(28)
        titleLabel.textColor = RetroColors.ink
        titleLabel.textAlignment = .center

        themeControl.selectedSegmentIndex = theme.rawValue
        themeControl.selectedSegmentTintColor = RetroColors.rust
        themeControl.setTitleTextAttributes([.foregroundColor: RetroColors.paper, .font: RetroFont.mono(13)], for: .selected)
        themeControl.setTitleTextAttributes([.foregroundColor: RetroColors.ink, .font: RetroFont.mono(13)], for: .normal)
        themeControl.addTarget(self, action: #selector(themeChanged), for: .valueChanged)

        pairsStepper.minimumValue = 3
        pairsStepper.maximumValue = 10
        pairsStepper.value = Double(pairs)
        pairsStepper.tintColor = RetroColors.ink
        pairsStepper.addTarget(self, action: #selector(pairsChanged), for: .valueChanged)
        pairsLabel.font = RetroFont.mono(16)
        pairsLabel.textColor = RetroColors.ink

        board.backgroundColor = RetroColors.felt
        board.layer.cornerRadius = 14
        board.layer.borderWidth = 5
        board.layer.borderColor = RetroColors.wood.cgColor

        scoreLabel.font = RetroFont.mono(18)
        scoreLabel.textColor = RetroColors.ink
        recordLabel.font = RetroFont.mono(18)
        recordLabel.textColor = RetroColors.rust
        recordLabel.textAlignment = .right

        logLabel.font = RetroFont.mono(12)
        logLabel.textColor = RetroColors.terminal
        logLabel.backgroundColor = RetroColors.ink
        logLabel.numberOfLines = 3
        logLabel.layer.cornerRadius = 6
        logLabel.clipsToBounds = true

        style(peekButton, title: "ПОДСМОТРЕТЬ", action: #selector(peek))
        style(restartButton, title: "ЗАНОВО", action: #selector(restart))

        let parts: [UIView] = [titleLabel, themeControl, pairsLabel, pairsStepper, board,
                               scoreLabel, recordLabel, logLabel, peekButton, restartButton]
        parts.forEach { view.addSubview($0) }
        startGame()
    }

    private func style(_ button: UIButton, title: String, action: Selector) {
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = RetroFont.mono(15)
        button.setTitleColor(RetroColors.ink, for: .normal)
        button.backgroundColor = RetroColors.paper
        button.layer.borderWidth = 2
        button.layer.borderColor = RetroColors.ink.cgColor
        button.layer.shadowColor = RetroColors.ink.cgColor
        button.layer.shadowOpacity = 1
        button.layer.shadowRadius = 0
        button.layer.shadowOffset = CGSize(width: 3, height: 3)
        button.addTarget(self, action: action, for: .touchUpInside)
    }

    // MARK: - Раскладка

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let safe = view.bounds.inset(by: view.safeAreaInsets).insetBy(dx: 16, dy: 6)
        var y = safe.minY

        titleLabel.frame = CGRect(x: safe.minX, y: y, width: safe.width, height: 36)
        y += 42
        themeControl.frame = CGRect(x: safe.minX, y: y, width: safe.width, height: 32)
        y += 42
        pairsLabel.frame = CGRect(x: safe.minX, y: y, width: safe.width / 2, height: 32)
        pairsStepper.frame.origin = CGPoint(x: safe.maxX - pairsStepper.frame.width, y: y)
        y += 44

        let buttonsY = safe.maxY - 44
        peekButton.frame = CGRect(x: safe.minX, y: buttonsY, width: safe.width / 2 - 8, height: 44)
        restartButton.frame = CGRect(x: safe.midX + 8, y: buttonsY, width: safe.width / 2 - 8, height: 44)
        logLabel.frame = CGRect(x: safe.minX, y: buttonsY - 14 - 58, width: safe.width, height: 58)
        scoreLabel.frame = CGRect(x: safe.minX, y: logLabel.frame.minY - 30, width: safe.width / 2, height: 24)
        recordLabel.frame = CGRect(x: safe.midX, y: logLabel.frame.minY - 30, width: safe.width / 2, height: 24)
        board.frame = CGRect(x: safe.minX, y: y, width: safe.width, height: scoreLabel.frame.minY - 10 - y)

        layoutCards()
        winStamp?.center = CGPoint(x: board.bounds.midX, y: board.bounds.midY)
    }

    private func layoutCards() {
        guard !cardViews.isEmpty else { return }
        let area = board.bounds.insetBy(dx: 14, dy: 14)
        let gap: CGFloat = 10
        let ratio: CGFloat = 0.7   // ширина : высота, как у игральной карты
        let count = cardViews.count

        // подбираем число колонок, при котором карты получаются крупнее всего
        var bestColumns = 1
        var bestWidth: CGFloat = 0
        for columns in 2...8 {
            let rows = (count + columns - 1) / columns
            let maxWidth = (area.width - gap * CGFloat(columns - 1)) / CGFloat(columns)
            let maxHeight = (area.height - gap * CGFloat(rows - 1)) / CGFloat(rows)
            let width = min(maxWidth, maxHeight * ratio)
            if width > bestWidth {
                bestWidth = width
                bestColumns = columns
            }
        }
        let size = CGSize(width: bestWidth, height: bestWidth / ratio)
        let rows = (count + bestColumns - 1) / bestColumns
        let totalWidth = CGFloat(bestColumns) * size.width + CGFloat(bestColumns - 1) * gap
        let totalHeight = CGFloat(rows) * size.height + CGFloat(rows - 1) * gap
        let originX = area.minX + (area.width - totalWidth) / 2
        let originY = area.minY + (area.height - totalHeight) / 2

        for (index, cardView) in cardViews.enumerated() {
            let row = index / bestColumns
            let column = index % bestColumns
            cardView.transform = .identity
            cardView.bounds = CGRect(origin: .zero, size: size)
            cardView.center = CGPoint(x: originX + CGFloat(column) * (size.width + gap) + size.width / 2,
                                      y: originY + CGFloat(row) * (size.height + gap) + size.height / 2)
            cardView.transform = CGAffineTransform(rotationAngle: tilts[index % tilts.count])
        }
    }

    // MARK: - Игра

    private func startGame() {
        game = RetroGame(theme: theme, pairs: pairs)
        game.onEvent = { [weak self] event in
            self?.handle(event)
        }

        winStamp?.removeFromSuperview()
        winStamp = nil
        cardViews.forEach { $0.removeFromSuperview() }
        cardViews = game.picks.map { pick -> RetroCardView in
            let cardView = RetroCardView()
            cardView.symbol = pick.symbol
            cardView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapCard(_:))))
            board.addSubview(cardView)
            return cardView
        }
        pairsLabel.text = "ПАР: \(pairs)"
        view.setNeedsLayout()
        refresh()

        // карты «раздаются» по одной
        for (index, cardView) in cardViews.enumerated() {
            cardView.alpha = 0
            UIView.animate(withDuration: 0.25, delay: 0.04 * Double(index), options: [], animations: {
                cardView.alpha = 1
            })
        }
    }

    @objc private func tapCard(_ gesture: UITapGestureRecognizer) {
        guard let cardView = gesture.view as? RetroCardView,
              let index = cardViews.firstIndex(of: cardView) else { return }
        game.flip(index)
    }

    private func handle(_ event: RetroGame.Event) {
        let current = game
        switch event {
        case .flipped(let index):
            turn(index, animated: true)
        case .matched(let a, let b):
            for index in [a, b] {
                let cardView = cardViews[index]
                UIView.animate(withDuration: 0.2, delay: 0.35, options: [], animations: {
                    cardView.transform = cardView.transform.scaledBy(x: 1.15, y: 1.15)
                }, completion: { [weak self] _ in
                    guard let self = self, self.game === current else { return }
                    self.turn(index, animated: false)
                    UIView.animate(withDuration: 0.2) {
                        self.view.setNeedsLayout()
                        self.view.layoutIfNeeded()
                    }
                })
            }
        case .missed(let a, let b):
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
                guard let self = self, self.game === current else { return }
                self.game.hideMissed()
                self.turn(a, animated: true)
                self.turn(b, animated: true)
            }
        case .finished:
            if game.score > record {
                UserDefaults.standard.set(game.score, forKey: recordKey)
            }
            showWinStamp()
        }
        refresh()
    }

    private func turn(_ index: Int, animated: Bool) {
        guard cardViews.indices.contains(index), game.picks.indices.contains(index) else { return }
        let pick = game.picks[index]
        let cardView = cardViews[index]
        if animated {
            UIView.transition(with: cardView, duration: 0.3, options: .transitionFlipFromTop) {
                cardView.show(faceUp: pick.isFaceUp, done: pick.isTaken)
            }
        } else {
            cardView.show(faceUp: pick.isFaceUp, done: pick.isTaken)
        }
    }

    private func refresh() {
        scoreLabel.text = "ОЧКИ: \(game.score)"
        recordLabel.text = "РЕКОРД: \(record)"
        logLabel.text = game.log.map { "  " + $0 }.joined(separator: "\n")
        peekButton.isEnabled = !game.peekUsed
        peekButton.alpha = game.peekUsed ? 0.4 : 1
    }

    private func showWinStamp() {
        let stamp = UILabel()
        stamp.text = "ПОБЕДА!"
        stamp.font = RetroFont.typewriter(42)
        stamp.textColor = RetroColors.rust
        stamp.textAlignment = .center
        stamp.backgroundColor = RetroColors.paper.withAlphaComponent(0.92)
        stamp.layer.borderColor = RetroColors.rust.cgColor
        stamp.layer.borderWidth = 4
        stamp.bounds = CGRect(x: 0, y: 0, width: 250, height: 80)
        stamp.center = CGPoint(x: board.bounds.midX, y: board.bounds.midY)
        stamp.transform = CGAffineTransform(rotationAngle: -0.2).scaledBy(x: 3, y: 3)
        stamp.alpha = 0
        board.addSubview(stamp)
        winStamp = stamp
        UIView.animate(withDuration: 0.35, delay: 0.6, options: .curveEaseIn, animations: {
            stamp.alpha = 1
            stamp.transform = CGAffineTransform(rotationAngle: -0.2)
        })
    }

    // MARK: - Элементы управления

    @objc private func themeChanged() {
        theme = RetroTheme(rawValue: themeControl.selectedSegmentIndex) ?? .food
        startGame()
    }

    @objc private func pairsChanged() {
        pairs = Int(pairsStepper.value)
        startGame()
    }

    @objc private func restart() {
        startGame()
    }

    @objc private func peek() {
        guard game.usePeek() else { return }
        refresh()
        let current = game
        for (index, cardView) in cardViews.enumerated() where !game.picks[index].isFaceUp {
            UIView.transition(with: cardView, duration: 0.25, options: .transitionFlipFromTop) {
                cardView.show(faceUp: true, done: false)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            guard let self = self, self.game === current else { return }
            for index in self.cardViews.indices where !self.game.picks[index].isFaceUp {
                self.turn(index, animated: true)
            }
        }
    }
}
