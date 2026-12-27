//
//  NextRiyalModel.swift
//  متجر الريال - Level 4 "ادفع بريال زيادة"
//
//  The facts and the rule of the game. No SwiftUI here, so it is easy to test.
//  Hadeel Awaji

import Foundation

/// A namespace for this level.
/// Why: five of us merge into one app. `NextRiyal.Round` can't clash with the
/// team's SwiftData `Round` and `Money`, or a teammate's own `Phase` or `Riyal`.
enum NextRiyal {

    // MARK: - Money

    enum Riyal: Int, CaseIterable, Sendable {
        case one = 1, five = 5, ten = 10

        /// The same names as the images in Assets: riyal_1, riyal_5, riyal_10.
        var imageName: String { "riyal_\(rawValue)" }

        var label: String { "\(arabic(rawValue)) ريال" }
    }

    /// One physical piece of money. Two 1-riyal coins are equal in value but are
    /// different pieces, so each needs its own id (the animation follows the id).
    struct Piece: Identifiable, Equatable, Sendable {
        let id = UUID()
        let riyal: Riyal
    }

    // MARK: - Round

    struct Round: Equatable, Sendable {
        /// 250 = 2.5 riyals. Why Int: Double can't store every decimal exactly.
        let priceInHalalas: Int
        let productName: String
        let productImageName: String

        var wholeRiyals: Int { priceInHalalas / 100 }
        var hasHalfRiyal: Bool { priceInHalalas % 100 == 50 }

        /// The "one riyal more" rule: 2.5 -> 3.
        var target: Int { wholeRiyals + 1 }

        /// "٢٫٥"
        var priceText: String {
            hasHalfRiyal ? "\(arabic(wholeRiyals))٫٥" : arabic(wholeRiyals)
        }

        /// How people say the price: "ريال ونص", "٢ ونص".
        var pricePhrase: String {
            guard hasHalfRiyal else { return "\(priceText) ريال" }
            return wholeRiyals == 1 ? "ريال ونص" : "\(arabic(wholeRiyals)) ونص"
        }

        /// Prices always end in 50 halalas, and grow by one riyal each round,
        /// so the learner repeats one idea with one small step at a time.
        /// Keep prices under 4: at 4.5 a 5-riyal note would be a fair answer.
        /// The last round (4.5 -> 5) is the only one where a note is right:
        /// one 5-riyal note pays exactly, and so do five 1-riyal coins.
        static let level: [Round] = [150, 250, 350, 450].map {
            Round(priceInHalalas: $0, productName: "شيبس", productImageName: "product_chips")
        }
    }

    // MARK: - Rule

    enum Phase: Equatable, Sendable {
        case empty, paying, overpaid, correct
    }

    /// The whole rule in one place: money in, phase out.
    /// Any money is fine as long as the total is exactly the target. A note is
    /// only wrong when it makes the total too big (5 for a target of 3).
    static func phase(for money: [Riyal], target: Int) -> Phase {
        let total = money.reduce(0) { $0 + $1.rawValue }

        if money.isEmpty { return .empty }
        if total > target { return .overpaid }
        return total == target ? .correct : .paying
    }

    // MARK: - Arabic numbers

    /// We swap the digits ourselves. Why: a formatter can still pick 1, 2, 3
    /// depending on the device, and the learner must always see ١ ٢ ٣.
    static func arabic(_ number: Int) -> String {
        let digits: [Character] = ["٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩"]
        let arabicCharacters: [Character] = String(number).map { character in
            guard let digit = character.wholeNumberValue else { return character }
            return digits[digit]
        }
        return String(arabicCharacters)
    }
}
