//
//  MoneyDenomination.swift
//  ryialGames
//
//  Created by Massah Abdulaziz Katzah on 17/07/1448 AH.
//

import Foundation

enum MoneyDenomination: Int, CaseIterable, Identifiable {
    case ten = 10
    case five = 5
    case one = 1

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .ten: return "١٠ ريال"
        case .five: return "٥ ريال"
        case .one: return "١ ريال"
        }
    }

    var addedMessage: String {
        switch self {
        case .ten: return "زدنا ١٠ ريال"
        case .five: return "زدنا ٥ ريال"
        case .one: return "زدنا ريال واحد"
        }
    }

    // عدّلي الأسماء هنا حسب أسماء صور العملات في Assets عندك
    var imageName: String {
        switch self {
        case .ten: return "riyal10"
        case .five: return "riyal5"
        case .one: return "riyal1"
        }
    }
}
