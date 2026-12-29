//
//  CashierView.swift
//  ryialGames
//
//  صفحة "عند الكاشير": ندفع المبلغ بالورقة والعملات
//

import SwiftUI

/// شاشة الكاشير: يطلب المبلغ، ونحط الفلوس في الخانات.
struct CashierView: View {
    @ObservedObject var viewModel: Level5ViewModel

    var body: some View {
        ZStack {
            ShopBackground(floorY: 495.1)
            Ellipse().fill(L5.tint).place(420, 120, 340, 420)
            L5Image("cashier").place(490, 128, 200, 240)
            CounterTable(topY: 340, slabHeight: 269, shoulder: 62, edge: 8, lip: 11)
            Register(x: 210, y: 250) {
                L5Text(viewModel.totalText, 36)
            }
            ForEach(Array(viewModel.itemImages.enumerated()), id: \.offset) { index, image in
                let x = (viewModel.itemImages.count == 1 ? 863 : 812) + CGFloat(index) * 102
                shadowEllipse.place(x, 395, 96, 14)
                CatalogImage(image, standing: true)
                    .frame(width: 96, height: 126, alignment: .bottom)
                    .place(x, 278, 96, 126)
            }
            speechBubble
            L5Card(radius: 28).place(150, 420, 880, 190)
            slots
            if viewModel.isFullyPaid {
                NextButton(title: "نستلم الكيس", fontSize: 28) { viewModel.takeBag() }
                    .helpHint(viewModel.helpPresses)
                    .place(350, 664, 480, 88)
            } else {
                // الأكبر على اليمين
                ForEach(Array(viewModel.cash.enumerated()), id: \.offset) { index, money in
                    moneyButton(money).place(750 - CGFloat(index) * 295, 634, 270, 164)
                }
            }
        }
    }

    private var shadowEllipse: some View { Ellipse().fill(L5.mid.opacity(0.35)) }

    private var speechBubble: some View {
        ZStack {
            L5Card(radius: 28).place(716, 136, 330, 84)
            PolyLine(points: [CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 0.8235), CGPoint(x: 0, y: 1)], closed: true)
                .fill(Color.white)
                .place(692, 192, 28, 34)
            L5Text(viewModel.cashierPrompt, 31).place(716, 136, 330, 84)
        }
    }

    // MARK: خانات الدفع

    /// الخانات من اليمين لليسار. الورقة أعرض من العملة.
    private func slotFrames(_ plan: [PaymentSlot]) -> [(x: CGFloat, width: CGFloat)] {
        let gap: CGFloat = 20, left: CGFloat = 170, right: CGFloat = 1010
        let notes = CGFloat(plan.filter { $0.money.isNote }.count)
        let coins = CGFloat(plan.count) - notes
        let available = right - left - gap * CGFloat(max(plan.count - 1, 0))
        // العملة ما تصغر عن ١٣٠، والباقي للأوراق.
        let noteWidth = notes > 0 ? min(320, (available - coins * 130) / notes) : 0
        let coinWidth = coins > 0 ? (available - notes * noteWidth) / coins : 0
        var edge = right
        return plan.map { slot in
            let width = slot.money.isNote ? noteWidth : coinWidth
            defer { edge -= width + gap }
            return (edge - width, width)
        }
    }

    private var slots: some View {
        let slots = viewModel.paymentSlots
        let frames = slotFrames(slots)
        return ForEach(slots) { slot in
            PaymentSlotView(slot: slot).place(frames[slot.id].x, 440, frames[slot.id].width, 150)
        }
    }

    private func moneyButton(_ money: BasketGame.Cash) -> some View {
        Button { viewModel.pay(money) } label: {
            ZStack {
                L5Card(radius: 26, shadow: L5.light, depth: 7, highlighted: viewModel.isRequested(money))
                VStack(spacing: -2) {
                    CatalogImage(money.image).frame(width: 231, height: 112)
                    L5Text(money.title, 24)
                }
            }
        }
        .buttonStyle(PressStyle())
        .helpHint(viewModel.helpPresses, isTarget: viewModel.isRequested(money))
        .accessibilityLabel(money.title)
    }
}

#Preview("عند الكاشير", traits: .landscapeLeft) {
    Level5Screen(viewModel: .preview { game in
        game.collectAll()
        game.goToCashier()
    }, onExit: {})
    .frame(width: L5.size.width, height: L5.size.height)
    .environment(\.layoutDirection, .leftToRight)
}

#Preview("استلمنا الكيس", traits: .landscapeLeft) {
    Level5Screen(viewModel: .preview { game in
        game.collectAll()
        game.goToCashier()
        game.payAll()
        game.takeBag()
    }, onExit: {})
    .frame(width: L5.size.width, height: L5.size.height)
    .environment(\.layoutDirection, .leftToRight)
}
