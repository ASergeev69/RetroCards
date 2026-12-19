import Foundation

struct Pick {
    let symbol: String
    let key: Int
    var isFaceUp = false
    var isTaken = false
}

// Модель. О событиях сообщает через замыкание onEvent.
final class RetroGame {

    enum Event {
        case flipped(Int)
        case matched(Int, Int)
        case missed(Int, Int)
        case finished
    }

    let theme: RetroTheme
    private(set) var picks: [Pick]
    private(set) var score = 0
    private(set) var combo = 0
    private(set) var moves = 0
    private(set) var peekUsed = false
    private(set) var log: [String] = []
    var onEvent: ((Event) -> Void)?

    private var selected: [Int] {
        return picks.indices.filter { picks[$0].isFaceUp && !picks[$0].isTaken }
    }

    var isWaiting: Bool { return selected.count == 2 }
    var isOver: Bool { return picks.allSatisfy { $0.isTaken } }

    init(theme: RetroTheme, pairs: Int) {
        self.theme = theme
        self.picks = theme.makeDeck(pairs: pairs).shuffled()
        write("НОВАЯ ИГРА: \(theme.title.uppercased()), ПАР \(pairs)")
    }

    func flip(_ index: Int) {
        guard picks.indices.contains(index), !isWaiting,
              !picks[index].isFaceUp, !picks[index].isTaken else { return }
        picks[index].isFaceUp = true
        onEvent?(.flipped(index))

        let open = selected
        guard open.count == 2 else { return }
        moves += 1
        let a = open[0], b = open[1]
        if theme.matches(picks[a], picks[b]) {
            combo += 1
            let gain = 5 * combo
            score += gain
            picks[a].isTaken = true
            picks[b].isTaken = true
            write("\(picks[a].symbol) + \(picks[b].symbol)  +\(gain)" + (combo > 1 ? "  КОМБО x\(combo)" : ""))
            onEvent?(.matched(a, b))
            if isOver {
                write("ПОБЕДА! ИТОГ: \(score) ЗА \(moves) ХОДОВ")
                onEvent?(.finished)
            }
        } else {
            combo = 0
            score -= 1
            write("\(picks[a].symbol) ≠ \(picks[b].symbol)  -1")
            onEvent?(.missed(a, b))
        }
    }

    func hideMissed() {
        for i in selected { picks[i].isFaceUp = false }
    }

    func usePeek() -> Bool {
        guard !peekUsed else { return false }
        peekUsed = true
        score -= 3
        write("ПОДСМОТРЕЛ ВСЕ КАРТЫ  -3")
        return true
    }

    private func write(_ line: String) {
        log.append("> " + line)
        if log.count > 3 {
            log.removeFirst(log.count - 3)
        }
    }
}
