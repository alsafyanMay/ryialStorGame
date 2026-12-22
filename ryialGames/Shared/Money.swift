import Foundation

// SHARED: Saudi money and Arabic numbers. Any money game can use these.

/// The raw value is the worth in riyals.
enum Money: Int {
    case one = 1
    case five = 5
    case ten = 10

    var isCoin: Bool { self == .one }
    var imageName: String { "riyal_\(rawValue)" }

    /// Read by VoiceOver.
    var name: String {
        switch self {
        case .one: "ريال واحد"
        case .five: "خمسة ريالات"
        case .ten: "عشرة ريالات"
        }
    }
}

enum ArabicNumber {
    // Always ٠١٢٣, whatever the iPad's region is.
    private static let locale = Locale(identifier: "ar_SA@numbers=arab")

    /// 3 -> "٣"
    static func text(_ number: Int) -> String {
        number.formatted(.number.locale(locale))
    }

    /// 250 halalas -> "٢٫٥"
    static func price(halalas: Int) -> String {
        (Double(halalas) / 100).formatted(.number.locale(locale))
    }
}
