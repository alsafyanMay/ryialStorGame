import Foundation

/// كل كلام المستوى في مكان واحد، نفس نصوص التصميم.
nonisolated enum BasketTexts {
    static func number(_ n: Int) -> String {
        String(String(n).map { c in
            guard let d = c.wholeNumberValue, let s = UnicodeScalar(0x0660 + d) else { return c }
            return Character(s)
        })
    }

    static let help = "نجمع القائمة ونروح للكاشير"

    static func riyal(_ n: Int) -> String { "\(number(n)) ريال" }

    static func title(_ phase: BasketGame.Phase) -> String {
        phase == .shopping ? "يلا نروح البقالة" : "عند الكاشير"
    }

    static func name(_ item: BasketGame.Item) -> String { item == .chips ? "شيبس" : "مويه" }

    static func name(_ shelf: BasketGame.Shelf) -> String {
        switch shelf {
        case .sweets: return "الحلويات"
        case .bread: return "الخبز"
        case .fridge: return "الثلاجة"
        }
    }

    static func place(of item: BasketGame.Item) -> String {
        item == .chips ? "الشيبس في رف الحلويات" : "المويه في الثلاجة"
    }

    /// الجملة اللي تقولها لولو تحت الرفوف.
    static func shoppingPrompt(_ game: BasketGame) -> String {
        guard let item = game.nextItem else { return "خلصنا القائمة!" }
        if game.hintFor == item { return place(of: item) }
        return item == .chips ? "وين نلقى الشيبس؟" : "باقي المويه. وين نلقاها؟"
    }

    static func cashierPrompt(_ game: BasketGame) -> String {
        guard let money = game.requestedMoney else { return "تم، شكرًا!" }
        return "عطني \(riyal(money.rawValue))"
    }

    static func popupTitle(_ popup: BasketGame.Popup) -> String {
        switch popup {
        case .chooseChips: return "أي شيبس نختار؟"
        case .chooseDrink: return "وين المويه؟"
        case .wrongShelf: return "مو هنا! نجرب مرة ثانية"
        case .wrongDrink: return "هذا شاني، نبي مويه"
        case .wrongMoney: return "قريب! نجرب مرة ثانية"
        }
    }

    static func popupDetail(_ popup: BasketGame.Popup) -> String {
        switch popup {
        case .chooseChips, .chooseDrink: return "اضغط على اللي تبيه"
        case .wrongShelf(let item): return place(of: item)
        case .wrongDrink: return "شوف القائمة: باقي المويه"
        case .wrongMoney(let money): return "الكاشير يبي \(riyal(money.rawValue))"
        }
    }

    /// الكلام اللي ينقرأ بصوت عالي للشاشة الحالية.
    static func spoken(_ game: BasketGame) -> String {
        if let popup = game.popup {
            return popupTitle(popup) + (popupTitle(popup).hasSuffix("؟") ? " " : ". ") + popupDetail(popup)
        }
        switch game.phase {
        case .shopping: return shoppingPrompt(game)
        case .cashier: return cashierPrompt(game)
        case .bag: return "تفضلي، شكرًا! دفعنا \(riyal(game.total))"
        case .reward: return "يا سلام! اشترينا من البقالة"
        }
    }
}
