//
//  NextRiyalModel.swift
//  متجر الريال - Level 4 "ادفع بريال زيادة"
//

import Foundation

enum NextRiyal {

    // MARK: - Money

    enum Riyal: Int, CaseIterable, Sendable {
        case one = 1, five = 5, ten = 10

        /// The same image names as the team's seed_data.json.
        var imageName: String {
            switch self {
            case .one:  "sar_1_coin"
            case .five: "sar_5"
            case .ten:  "sar_10"
            }
        }

        var label: String { "\(arabic(rawValue)) ريال" }
    }

    struct Piece: Identifiable, Equatable, Sendable {
        let id = UUID()
        let riyal: Riyal
    }

    // MARK: - Round

    struct Round: Equatable, Sendable {
       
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

     
        static let level: [Round] = [150, 250, 350].map {
            Round(priceInHalalas: $0, productName: "شيبس", productImageName: "product_chips")
        }
    }

    // MARK: - Rule

    enum Phase: Equatable, Sendable {
        case empty, paying, overpaid, correct
    }

    /// The whole rule in one place: money in, phase out.
    static func phase(for money: [Riyal], target: Int) -> Phase {
        let total = money.reduce(0) { $0 + $1.rawValue }

        if money.isEmpty { return .empty }
        if total > target || money.contains(where: { $0 != .one }) { return .overpaid }
        return total == target ? .correct : .paying
    }

    // MARK: - Arabic numbers


    static func arabic(_ number: Int) -> String {
        let digits: [Character] = ["٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩"]
        let arabicCharacters: [Character] = String(number).map { character in
            guard let digit = character.wholeNumberValue else { return character }
            return digits[digit]
        }
        return String(arabicCharacters)
    }
}
