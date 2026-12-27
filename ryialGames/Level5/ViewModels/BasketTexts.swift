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

    /// السعر بالأرقام: ٥٫٥
    static func price(_ value: Double) -> String {
        let whole = Int(value)
        return value > Double(whole) ? "\(number(whole))٫٥" : number(whole)
    }

    static func riyal(_ n: Int) -> String { "\(number(n)) ريال" }

    /// السعر مثل ما ينقال، نفس مستوى «ادفع بريال زيادة»: «ريال ونص»، «٥ ونص».
    static func phrase(_ value: Double) -> String {
        let whole = Int(value)
        guard value > Double(whole) else { return riyal(whole) }
        return whole == 1 ? "ريال ونص" : "\(number(whole)) ونص"
    }

    static func name(_ stage: BasketGame.Stage) -> String { "المرحلة \(number(stage.rawValue))" }

    static func title(_ phase: BasketGame.Phase) -> String {
        phase == .shopping ? "يلا نروح البقالة" : "عند الكاشير"
    }

    static func place(of item: BasketGame.Item) -> String {
        item.shelf == .fridge ? "نلقى \(item.name) في الثلاجة" : "نلقى \(item.name) في رف \(item.shelf.rawValue)"
    }

    /// الجملة اللي تقولها لولو تحت الرفوف.
    static func shoppingPrompt(_ game: BasketGame) -> String {
        guard let item = game.nextItem else { return "خلصنا القائمة!" }
        if game.hintFor == item { return place(of: item) }
        if game.collectedCount == 0 { return "وين نلقى \(item.name)؟" }
        let isLast = game.collectedCount == game.lines.count - 1
        return (isLast ? "باقي" : "الحين") + " \(item.name). أي رف؟"
    }

    static func cashierPrompt(_ game: BasketGame) -> String {
        guard let money = game.requestedMoney else { return "تم، شكرًا!" }
        return game.isAtExtraRiyal ? "فيه نص، نزيد ريال" : "عطني \(riyal(money.value))"
    }

    static func popupTitle(_ popup: BasketGame.Popup) -> String {
        switch popup {
        case .choose(let line): return "نختار \(line.item.name)"
        case .wrongShelf: return "مو هنا! نجرب مرة ثانية"
        case .wrongItem(_, let wanted): return "نبي \(wanted.name)"
        case .wrongMoney: return "قريب! نجرب مرة ثانية"
        }
    }

    static func popupDetail(_ popup: BasketGame.Popup) -> String {
        switch popup {
        case .choose: return "اضغط على اللي في القائمة"
        case .wrongShelf(let item): return place(of: item)
        case .wrongItem(let picked, _): return "اخترنا \(picked.name). نجرب مرة ثانية"
        case .wrongMoney(let money): return "الكاشير يبي \(riyal(money.value))"
        }
    }

    /// الكلام اللي ينقرأ بصوت عالي للشاشة الحالية.
    static func spoken(_ game: BasketGame) -> String {
        if let popup = game.popup { return popupTitle(popup) + ". " + popupDetail(popup) }
        switch game.phase {
        case .shopping: return shoppingPrompt(game)
        case .cashier:
            let start = game.paidCount == 0 ? "المجموع \(phrase(game.total)). " : ""
            return start + cashierPrompt(game)
        case .bag: return "تفضلي، شكرًا! دفعنا \(riyal(game.amountToPay))"
        case .reward: return "يا سلام! اشترينا من البقالة"
        }
    }
}
