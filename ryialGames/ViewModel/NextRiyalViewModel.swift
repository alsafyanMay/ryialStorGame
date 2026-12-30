//
//  NextRiyalViewModel.swift
//  متجر الريال - Level 4 "ادفع بريال زيادة"
//  Hadeel Awaji
//
//  Holds the state, handles taps, and decides what Lulu writes.
//  No colors or layout here: that is the view's job.
//

import Observation
import UIKit

@MainActor
@Observable
final class NextRiyalViewModel {

    // MARK: - Stored state (only what we can't compute)

    let rounds: [NextRiyal.Round]
    private(set) var roundIndex = 0

    /// The money in the tray, in the order it was paid.
    /// Why a growing list and not a row of empty places: the number of empty
    /// places would tell the answer. Now the learner has to think "is it enough?".
    private(set) var paid: [NextRiyal.Piece] = []

    /// One piece of each kind. The tapped piece itself moves to the tray and a
    /// fresh copy takes its place, which is what makes the wallet unlimited.
    private(set) var wallet = NextRiyal.Riyal.allCases.map { NextRiyal.Piece(riyal: $0) }

    /// Stored because the popup waits 0.6 s after the phase becomes `overpaid`.
    private(set) var isPopupVisible = false

    private(set) var isHintVisible = false        // gold border on the 1-riyal coin
    private(set) var shakeCount = 0               // each change plays one shake
    private(set) var areNotesLocked = false       // 5 and 10 rest after "نجرب"
    private(set) var isExplainingHalalas = false  // Lulu is talking about the 50 halalas

    /// Times the "too much money" popup appeared. The stars come from it.
    private(set) var mistakes = 0
    var stars: Int { LevelStars.count(mistakes: mistakes) }

    /// Internal, not private, so a test can wait for the popup.
    @ObservationIgnored private(set) var popupTask: Task<Void, Never>?
    @ObservationIgnored private let popupDelay: Duration

    /// The team's recorded voices, handed in by the view (it has the @Query).
    @ObservationIgnored var voices: [Voice] = []

    /// Why a `nil` default: default values can run outside the main actor, but
    /// the body of this init always runs on it, so we read the rounds there.
    init(
        rounds: [NextRiyal.Round]? = nil,
        popupDelay: Duration = .milliseconds(600)
    ) {
        // First play: easy to hard. After the level is finished: a new order.
        let rounds = rounds ?? RoundOrder.next(NextRiyal.Round.level, level: 4) { $0.priceInHalalas }
        precondition(!rounds.isEmpty, "The level needs at least one round")
        self.rounds = rounds
        self.popupDelay = popupDelay
    }

    // MARK: - Derived state (always in sync with the tray)

    var round: NextRiyal.Round { rounds[roundIndex] }
    var target: Int { round.target }

    var phase: NextRiyal.Phase {
        NextRiyal.phase(for: paid.map(\.riyal), target: target)
    }

    /// How much money is in the tray: a 5-riyal note counts as 5.
    var paidTotal: Int { paid.reduce(0) { $0 + $1.riyal.rawValue } }

    /// Room for one more than the answer, so the learner can go past it and learn.
    var canAddMore: Bool {
        (phase == .empty || phase == .paying) && paid.count < target + 1
    }

    var missingHalalas: Int { round.missingHalalas(afterPaying: paidTotal) }
    var isEnough: Bool { missingHalalas == 0 }

    /// The moment the lesson is about: all the whole riyals of the price are
    /// paid (3 for 3.5), and it is still not enough.
    var isJustShort: Bool { paidTotal == round.wholeRiyals && round.hasHalfRiyal }

    // MARK: - Texts

    var luluLine: String {
        if isExplainingHalalas { return "هذي ٥٠ هللة، يعني نص ريال" }
        if phase == .correct { return "كذا تكفي! دفعنا \(NextRiyal.riyals(paidTotal))" }
        // Too much money: never ask for one more riyal here.
        if phase == .overpaid { return popupTitle }
        if areNotesLocked { return "نحط ريال ريال" }
        if isHintVisible { return "اضغط على الريال" }
        if paidTotal == 0 { return "السعر \(round.pricePhrase)، كم ندفع؟" }
        if isJustShort {
            let paidWords = paidTotal == 1 ? "ريال واحد ما يكفي" : "\(NextRiyal.riyals(paidTotal)) ما تكفي"
            return "\(paidWords)، باقي نص"
        }
        return "كمان ريال"
    }

    /// Under the "is it enough?" bar.
    var enoughText: String {
        guard paidTotal > 0 else { return "" }
        return isEnough ? "تكفي" : "ما تكفي، باقي \(NextRiyal.amount(halalas: missingHalalas))"
    }

    var successText: String { "صح! \(NextRiyal.riyals(paidTotal))" }
    let popupTitle = "هذي أكثر من السعر"
    var popupMessage: String { "نبي \(NextRiyal.riyals(target)) بس" }

    // MARK: - Screen life

    /// Cancels the pending popup and the voice when the learner leaves.
    func stop() {
        popupTask?.cancel()
        VoicePlayer.shared.stop(ifKeyStartsWith: "lvl4_round")
    }

    /// Lulu reads the question of the current round.
    func playQuestion() { playVoice("q") }

    // MARK: - Taps

    func isLocked(_ riyal: NextRiyal.Riyal) -> Bool { areNotesLocked && riyal != .one }

    func tapWallet(_ riyal: NextRiyal.Riyal) {
        // After a note lands we wait for the popup, so a double tap does nothing.
        guard phase == .empty || phase == .paying,
              canAddMore,
              !isLocked(riyal),
              let index = wallet.firstIndex(where: { $0.riyal == riyal })
        else { return }

        paid.append(wallet[index])
        wallet[index] = NextRiyal.Piece(riyal: riyal)
        clearHelp()
        areNotesLocked = false

        switch phase {
        case .overpaid: showPopupSoon()
        case .correct:
            announce("صح! \(luluLine)")
            playVoice("right")
        case .empty, .paying:
            announce(luluLine)
            // "ما تكفي، باقي نص": the voice that explains why one more riyal.
            if isJustShort { playVoice("short") }
        }
    }

    /// Tapping money in the tray sends it back to the wallet.
    func takeBack(at position: Int) {
        guard paid.indices.contains(position), phase != .correct, !isPopupVisible else { return }

        let piece = paid.remove(at: position)
        // The same piece goes back, so the animation can follow it home.
        if let index = wallet.firstIndex(where: { $0.riyal == piece.riyal }) {
            wallet[index] = piece
        }
        clearHelp()

        // The learner fixed it alone before the popup: no need to interrupt.
        if phase != .overpaid {
            popupTask?.cancel()
            announce(luluLine)
        }
    }

    /// Used by the "+" place in the tray and by the help button.
    func showHint() {
        guard phase == .empty || phase == .paying else {
            repeatLine()
            return
        }
        isExplainingHalalas = false
        isHintVisible = true
        shakeCount += 1
        announce(luluLine)
    }

    func tapHalalas() {
        guard phase != .overpaid else { return }
        isExplainingHalalas = true
        announce(luluLine)
    }

    /// The speaker button: Lulu reads the question again.
    func repeatLine() {
        announce(luluLine)
        playQuestion()
    }

    /// "نجرب": takes back only the notes. Correct coins stay, because
    /// losing good work feels like a punishment.
    func retry() {
        guard phase == .overpaid else { return }
        popupTask?.cancel()
        paid.removeAll { $0.riyal != .one }
        isPopupVisible = false
        areNotesLocked = true
        isHintVisible = true
        announce(luluLine)
    }

    /// "التالي": the next round, or `onFinish` after the last one.
    func next(onFinish: () -> Void) {
        guard phase == .correct else { return }
        guard roundIndex + 1 < rounds.count else {
            RoundOrder.save(rounds.map { String($0.priceInHalalas) }, level: 4)
            onFinish()
            return
        }
        roundIndex += 1
        paid = []
        clearHelp()
        announce(luluLine)
        playQuestion()
    }

    // MARK: - Helpers

    /// Reads the line for VoiceOver users. The recorded voices are in `playVoice`.
    private func announce(_ text: String) {
        guard UIAccessibility.isVoiceOverRunning else { return }
        UIAccessibility.post(notification: .announcement, argument: text)
    }

    /// Plays "lvl4_round1_q", "lvl4_round1_short", "lvl4_round1_right", "lvl4_round1_wrong"...
    /// The number is the price, not the position, because the rounds get shuffled.
    private func playVoice(_ part: String) {
        VoicePlayer.shared.play(key: "lvl4_round\(round.wholeRiyals)_\(part)", voices: voices)
    }

    private func clearHelp() {
        isHintVisible = false
        isExplainingHalalas = false
    }

    /// A short pause (not a countdown), so the learner sees the note land first.
    private func showPopupSoon() {
        popupTask?.cancel()
        popupTask = Task { [weak self, popupDelay] in
            try? await Task.sleep(for: popupDelay)
            guard !Task.isCancelled, let self, self.phase == .overpaid else { return }
            self.mistakes += 1
            self.isPopupVisible = true
            self.announce("\(self.popupTitle). \(self.popupMessage)")
            self.playVoice("wrong")
        }
    }
}
