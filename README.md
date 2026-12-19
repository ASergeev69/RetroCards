# RetroCards

Игра на поиск пар карточек (Concentration) для iOS, Swift + UIKit, паттерн MVC.

Ретро-стиль: карточный стол с зелёным сукном, карты как игральные (значки по углам) и лежат с лёгким наклоном. Тема и число пар меняются прямо на экране (UISegmentedControl и UIStepper), журнал ходов в стиле терминала, комбо-очки, рекорд в UserDefaults, штамп «ПОБЕДА!». Раскладка считается вручную во viewDidLayoutSubviews.

## Как запустить

1. Скачать: Code → Download ZIP, распаковать.
2. Открыть `RetroCards.xcodeproj` в Xcode 14 или новее.
3. Выбрать симулятор iPhone (или My Mac (Designed for iPad)) и нажать ▶.

Для запуска на своём iPhone: Signing & Capabilities → Team → свой Apple ID, и поменять Bundle Identifier на уникальный.
