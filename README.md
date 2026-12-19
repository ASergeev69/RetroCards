# RetroCards

Игра Concentration (поиск пар карточек) для iOS по лекциям курса АМУ (на основе Stanford CS193p): Swift, UIKit, Storyboard, паттерн MVC.

Бежевый фон, 20 карт (5×4), коричневая рубашка, эмодзи еды, оранжевая обводка счётчика «ХОДЫ».

## Что внутри

- `Card.swift` — модель карты: `struct Card: Hashable`, уникальный `identifier` через статический `identifierFactory`.
- `Concentration.swift` — модель игры: `struct Concentration`, `mutating func chooseCard(at:)`, вычисляемое свойство `indexOfTheOneAndOnlyFaceUpCard`, `assert`, перемешивание `cards.shuffle()`, `extension Collection { oneAndOnly }`.
- `ViewController.swift` — контроллер: `@IBOutlet var cardButtons`, `@IBAction touchCard`, `lazy var game`, `flipCount` с `didSet`, `updateViewFromModel()`, словарь `[Card: String]` для эмодзи, `extension Int { arc4random }`, кнопки «новая игра» (случайная тема), «смешать» и «подсказка», счёт очков.
- `Concentration` также считает очки (+2 за пару, −1 за промах и подсказку), умеет `shuffle()` и `hint()`.
- `Main.storyboard` — кнопки-карты в Stack View (Fill Equally) на Auto Layout, привязка к Safe Area.

## Как запустить

1. Code → Download ZIP, распаковать.
2. Открыть `RetroCards.xcodeproj` в Xcode 14 или новее.
3. Выбрать симулятор iPhone (или My Mac (Designed for iPad)) и нажать ▶.
