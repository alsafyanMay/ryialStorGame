//
//  WalletResultView.swift
//  ryialGames
//
//  المحفظة بعد «هل تكفي؟»: صفحة «تكفي!» والباقي، أو رسالة «ما تكفي» فوق صفحة السعر.
//  المقاسات من ملف السكتش (1180×820)،
//  والأزرار والألوان نفس باقي الألعاب (Level5/Views).
//

import SwiftData
import SwiftUI

/// اللي تعرضه الصفحة. نحفظه أول ما تنفتح عشان ما يتغير الكلام وهي تتقفل.
struct WalletResult {
    let price: Int
    let balance: Int
    /// الأوراق والعملات اللي ندفعها.
    let paid: [MoneyDenomination]
    /// اللي يبقى معنا بعد الدفع.
    let remaining: [MoneyDenomination]

    /// اللي نعطيه البائع. ممكن يكون أكثر من السعر إذا ما عندنا فكّة.
    var handedOver: Int { paid.reduce(0) { $0 + $1.rawValue } }
    var change: Int { max(0, handedOver - price) }
}

struct WalletResultView: View {
    var viewModel: WalletViewModel
    @State private var result: WalletResult
    @Environment(\.modelContext) private var context

    init(viewModel: WalletViewModel) {
        _ = Level5Fonts.registerOnce
        self.viewModel = viewModel
        _result = State(wrappedValue: viewModel.makeResult())
    }

    var body: some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / L5.size.width, geometry.size.height / L5.size.height)
            screen
                .frame(width: L5.size.width, height: L5.size.height)
                .scaleEffect(scale)
                .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
        .background(L5.wall)
        .ignoresSafeArea()
        .preferredColorScheme(.light)
        // الإحداثيات من التصميم، فما نبيها تنقلب. كل نص يرجع لليمين داخل L5Text.
        .environment(\.layoutDirection, .leftToRight)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { speak() }
    }

    private func speak() {
        VoicePlayer.shared.play(key: "wallet-you-can-buy", context: context)
    }

    private var screen: some View {
        ZStack {
            background
            topBar
            banner.place(24, 112, 1132, 92)
            enoughCards
            whiteButton("تمام", showsCheck: true) { viewModel.backToWallet() }
                .place(390, 708, 400, 80)
        }
    }

    // MARK: - الخلفية والشريط اللي فوق

    private var background: some View {
        ZStack {
            // تكملة الألوان على الجنبين وفوق وتحت في الآيبادات الثانية
            Rectangle().fill(L5.cloud).place(-400, -400, 1980, 520)
            Rectangle().fill(L5.mid).place(-400, 640, 1980, 600)
            Rectangle().fill(L5.deep).place(-400, 658, 1980, 600)
            Rectangle().fill(L5.wall).place(0, 0, 1180, 820)
            PayMoreCloud().fill(L5.cloud).place(0, 0, 1180, 150)
            Hill().fill(L5.mid).place(0, 595, 1180, 225)
            Hill().fill(L5.deep).place(0, 613, 1180, 207)
        }
    }

    private var topBar: some View {
        ZStack {
            Button { viewModel.backToPrice() } label: {
                ZStack {
                    L5Card(radius: 26)
                    HStack(spacing: 14) {
                        L5Text("رجوع", 21, color: L5.deep)
                        PolyLine.chevronRight.line(L5.deep, 3).frame(width: 7, height: 14)
                    }
                }
            }
            .buttonStyle(PressStyle())
            .place(1016, 34, 140, 52)
            .accessibilityLabel("رجوع")

            ZStack {
                L5Card(radius: 30)
                L5Text("محفظتي", 25)
            }
            .place(380, 30, 420, 60)

            Button { speak() } label: {
                ZStack {
                    L5Card(radius: 26)
                    Image(systemName: "speaker.wave.2")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(L5.deep)
                }
            }
            .buttonStyle(PressStyle())
            .place(24, 34, 52, 52)
            .accessibilityLabel("اسمع النتيجة")
        }
    }

    private var banner: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 46).fill(L5.greenFill)
            RoundedRectangle(cornerRadius: 43).line(L5.greenLine, 6).padding(3)
            HStack(spacing: 23) {
                L5Text("تكفي!", 42, color: L5.green)
                PolyLine.check.line(L5.green, 7.2).frame(width: 28, height: 19)
            }
        }
    }

    // MARK: - البطاقات

    private var enoughCards: some View {
        ZStack {
            card("ندفع", result.price) {
                MoneyPile(pieces: result.paid, showsPlus: true)
                    .frame(width: 510, height: result.change > 0 ? 170 : 220)
                    .place(20, result.change > 0 ? 146 : 156, 510, result.change > 0 ? 170 : 220)
                if result.change > 0 {
                    L5Text("نعطيه \(BasketTexts.number(result.handedOver))، ويرجّع لنا \(BasketTexts.number(result.change))",
                           24, color: L5.ink.opacity(0.72))
                        .place(20, 336, 510, 36)
                }
            }
            .place(606, 226, 550, 396)

            card("يبقى معنا", result.balance - result.price) {
                if result.remaining.isEmpty {
                    L5Text("خلصت فلوسنا", 28, color: L5.ink.opacity(0.72)).place(24, 230, 510, 42)
                } else {
                    MoneyPile(pieces: result.remaining).place(24, 156, 510, 220)
                }
            }
            .place(24, 226, 558, 396)
        }
    }

    private func card<Content: View>(_ title: String, _ amount: Int,
                                     @ViewBuilder content: () -> Content) -> some View {
        ZStack {
            L5Card(radius: 28)
            L5Text(title, 28).place(20, 18, 510, 42)
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                L5Text("ريال", 28)
                L5Text(BasketTexts.number(amount), 50)
            }
            .place(20, 60, 510, 75)
            content()
        }
    }

    // MARK: - الأزرار

    private func whiteButton(_ title: String, showsCheck: Bool = false,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                L5Card(radius: 26, shadow: L5.light, depth: 7)
                HStack(spacing: 14) {
                    if showsCheck {
                        PolyLine.check.line(L5.deep, 3.5).frame(width: 16, height: 11)
                    }
                    L5Text(title, 28, color: L5.deep)
                }
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(title)
    }
}

// MARK: - رسالة ما تكفي

/// تطلع فوق صفحة السعر، بدون ما ننتقل لصفحة ثانية.
struct NotEnoughPopup: View {
    var viewModel: WalletViewModel

    init(viewModel: WalletViewModel) {
        _ = Level5Fonts.registerOnce
        self.viewModel = viewModel
    }

    var body: some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / L5.size.width, geometry.size.height / L5.size.height)
            popup
                .frame(width: L5.size.width, height: L5.size.height)
                .scaleEffect(scale)
                .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
        .ignoresSafeArea()
        .environment(\.layoutDirection, .leftToRight)
    }

    private var popup: some View {
        ZStack {
            PopupDim()
            L5Card(radius: 40, shadow: L5.light, depth: 8).place(270, 150, 640, 550)
            Circle().fill(Color.white).place(510, 100, 160, 160)
            ZStack {
                Circle().fill(L5.wallLine)
                L5Image("girl_avatar").frame(width: 150, height: 160).offset(y: 14)
            }
            .frame(width: 144, height: 144)
            .clipShape(Circle())
            .place(518, 108, 144, 144)
            L5Text("ما تكفي، ناقصنا \(BasketTexts.riyal(viewModel.missingAmount))", 36)
                .place(270, 270, 640, 54)
            L5Text("السعر \(BasketTexts.number(viewModel.enteredPrice))، ومعنا \(BasketTexts.number(viewModel.totalBalance))",
                   24, bold: false, color: L5.ink.opacity(0.72))
                .place(270, 328, 640, 36)
            MoneyPile(pieces: viewModel.missingNotes).place(335, 384, 510, 160)
            if !viewModel.canAddMoney {
                // الأهل مقفلين الإضافة، أو المحفظة وصلت حدها.
                cheaperButton.place(420, 580, 340, 76)
            } else {
                cheaperButton.place(602, 580, 276, 76)
                addButton.place(302, 580, 276, 76)
            }
        }
    }

    private var cheaperButton: some View {
        Button { viewModel.chooseCheaper() } label: {
            ZStack {
                L5Card(radius: 26, fill: L5.gold, shadow: L5.goldShadow, depth: 6)
                L5Text("نختار شي أرخص", 26, color: L5.goldInk)
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("نختار شي أرخص")
    }

    private var addButton: some View {
        Button { viewModel.addMoreMoney() } label: {
            ZStack {
                L5Card(radius: 26, fill: L5.tint, shadow: L5.light, depth: 6)
                HStack(spacing: 14) {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(L5.deep)
                    L5Text("أضف فلوس", 26, color: L5.deep)
                }
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("أضف فلوس")
    }
}

// MARK: - الفلوس

/// أوراق وعملات مرتبة من اليمين. تصغر إذا كثرت، وإذا زادت عن ١٠ نكتب عددها ×.
private struct MoneyPile: View {
    let pieces: [MoneyDenomination]
    /// علامة + بين قطعتين.
    var showsPlus = false

    private static let width: CGFloat = 510

    var body: some View {
        if pieces.count > 10 {
            HStack(spacing: 26) {
                // آخر وحدة على اليسار، فالأكبر يطلع على اليمين
                ForEach(Array(groups.reversed().enumerated()), id: \.offset) { _, group in
                    VStack(spacing: 10) {
                        image(group.piece, height: 74)
                        L5Text("× \(BasketTexts.number(group.count))", 28, color: L5.deep)
                    }
                }
            }
        } else {
            let height = pieceHeight
            VStack(spacing: 18) {
                ForEach(Array(rows(height).enumerated()), id: \.offset) { _, row in
                    HStack(spacing: 10) {
                        ForEach(Array(row.reversed().enumerated()), id: \.offset) { index, piece in
                            if index > 0 && showsPlus && pieces.count == 2 { L5Text("+", 40) }
                            image(piece, height: height)
                        }
                    }
                }
            }
        }
    }

    private var groups: [(piece: MoneyDenomination, count: Int)] {
        MoneyDenomination.allCases.compactMap { piece in
            let count = pieces.filter { $0 == piece }.count
            return count > 0 ? (piece, count) : nil
        }
    }

    private func image(_ piece: MoneyDenomination, height: CGFloat) -> some View {
        Image("riyal_\(piece.rawValue)")
            .resizable()
            .scaledToFit()
            .frame(width: Self.width(of: piece, height), height: height)
            .accessibilityLabel(piece.title)
    }

    private static func width(of piece: MoneyDenomination, _ height: CGFloat) -> CGFloat {
        piece == .one ? height : height * 2.07
    }

    /// أكبر حجم ندخّل فيه القطع كلها في صفين بالكثير.
    private var pieceHeight: CGFloat {
        if pieces.count == 1 { return 145 }
        if pieces.count == 2 { return 100 }
        return [76, 66, 58, 50, 44].first { rows($0).count <= 2 } ?? 44
    }

    private func rows(_ height: CGFloat) -> [[MoneyDenomination]] {
        var rows: [[MoneyDenomination]] = [[]]
        var used: CGFloat = 0
        for piece in pieces {
            let width = Self.width(of: piece, height)
            if used > 0 && used + 10 + width > Self.width {
                rows.append([])
                used = 0
            }
            used += width + (used > 0 ? 10 : 0)
            rows[rows.count - 1].append(piece)
        }
        return rows
    }
}

private extension L5 {
    static let cloud = Color(l5: 0xEFE9F6)
}

#Preview("تكفي", traits: .landscapeLeft) {
    WalletResultView(viewModel: .preview(price: 15))
}

#Preview("ما تكفي", traits: .landscapeLeft) {
    NotEnoughPopup(viewModel: .preview(price: 45))
}
