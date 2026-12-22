import Foundation
import Observation

// VIEWMODEL: what is happening in the game. No colors or layout here.

@MainActor
@Observable
final class NextRiyalViewModel {
    let rounds = NextRiyalRound.all

    private(set) var roundIndex = 0
    private(set) var wallet: [NextRiyalPiece] = []
    private(set) var tray: [NextRiyalPiece] = []
    private(set) var hintCount = 0 // goes up on every hint, so the coin shakes again

    init() {
        startRound()
    }

    // MARK: - State (calculated, so it can never be out of date)

    var round: NextRiyalRound { rounds[roundIndex] }
    var isLastRound: Bool { roundIndex == rounds.count - 1 }
    var paid: Int { tray.reduce(0) { $0 + $1.money.rawValue } }
    var isCorrect: Bool { phase == .correct }

    var phase: NextRiyalPhase {
        if paid < round.target { return .paying }
        return paid == round.target ? .correct : .tooMuch
    }

    /// The place for the next coin.
    var nextSlot: Int? { phase == .paying ? tray.count : nil }

    /// The coin to tap next.
    var hintedCoin: NextRiyalPiece? {
        wallet.first { $0.money == .one && !tray.contains($0) }
    }

    /// Only the last piece can be too much, because paying stops there.
    var extraPiece: NextRiyalPiece? { phase == .tooMuch ? tray.last : nil }

    // MARK: - Text

    var takeTitle: String { "خذ \(ArabicNumber.text(round.riyals))" }
    let addTitle = "زد ١"

    /// The one sentence at the top of the screen.
    var instruction: String {
        switch phase {
        case .paying: tray.count < round.riyals ? takeTitle : addTitle
        case .tooMuch: "المبلغ أكثر من المطلوب"
        case .correct: "صح! أحسنت"
        }
    }

    var priceText: String { ArabicNumber.price(halalas: round.priceInHalalas) }

    var changeText: String {
        let change = round.target * 100 - round.priceInHalalas
        return change == 50 ? "نص ريال" : "\(ArabicNumber.text(change)) هللة"
    }

    // MARK: - Actions

    func pay(_ piece: NextRiyalPiece) {
        guard phase == .paying, !tray.contains(piece) else { return }
        tray.append(piece)
    }

    func takeBack(_ piece: NextRiyalPiece) {
        guard phase == .paying else { return }
        tray.removeAll { $0 == piece }
    }

    func tryAgain() {
        guard phase == .tooMuch else { return }
        tray.removeLast()
    }

    func showHint() {
        hintCount += 1
    }

    func nextRound() {
        guard isCorrect, !isLastRound else { return }
        roundIndex += 1
        startRound()
    }

    private func startRound() {
        tray = []
        wallet = round.wallet.enumerated().map { index, money in
            NextRiyalPiece(id: roundIndex * 100 + index, money: money)
        }
    }
}
