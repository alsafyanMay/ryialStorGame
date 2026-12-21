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
            shadowEllipse.place(812, 395, 96, 14)
            shadowEllipse.place(922, 395, 56, 14)
            L5Image("lays_mango").place(817, 282, 84, 122)
            L5Image("nova_water").place(929, 276, 40, 128)
            speechBubble
            RaisedCard(radius: 28).place(150, 420, 880, 190)
            slots
            if viewModel.isFullyPaid {
                NextButton(title: "نستلم الكيس", fontSize: 28) { viewModel.takeBag() }
                    .place(350, 664, 480, 88)
            } else {
                moneyButton(.five).place(620, 634, 380, 164)
                moneyButton(.one).place(180, 634, 380, 164)
            }
        }
    }

    private var shadowEllipse: some View { Ellipse().fill(L5.mid.opacity(0.35)) }

    private var speechBubble: some View {
        ZStack {
            RaisedCard(radius: 28).place(716, 136, 330, 84)
            PolyLine(points: [CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 0.8235), CGPoint(x: 0, y: 1)], closed: true)
                .fill(Color.white)
                .place(692, 192, 28, 34)
            L5Text(viewModel.cashierPrompt, 32).place(716, 136, 330, 84)
        }
    }

    // MARK: خانات الدفع

    /// الخانات من اليمين لليسار. الخمسة أعرض من الريال.
    private func slotFrames(_ plan: [PaymentSlot]) -> [(x: CGFloat, width: CGFloat)] {
        let gap: CGFloat = 20, left: CGFloat = 170, right: CGFloat = 1010
        let fives = CGFloat(plan.filter { $0.money == .five }.count)
        let ones = CGFloat(plan.count) - fives
        let available = right - left - gap * CGFloat(max(plan.count - 1, 0))
        let fiveWidth: CGFloat = 320
        let oneWidth = ones > 0 ? (available - fives * fiveWidth) / ones : 0
        var edge = right
        return plan.map { slot in
            let width = slot.money == .five ? fiveWidth : oneWidth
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

    private func moneyButton(_ money: BasketGame.Money) -> some View {
        Button { viewModel.pay(money) } label: {
            ZStack {
                RaisedCard(radius: 26, shadow: L5.light, depth: 7, highlighted: viewModel.isRequested(money))
                VStack(spacing: -2) {
                    L5Image(money.imageName).frame(width: 231, height: 112)
                    L5Text(money.title, 24)
                }
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(money.title)
    }
}

#Preview("عند الكاشير", traits: .landscapeLeft) {
    Level5Screen(viewModel: .preview { game in
        game.tapShelf(.sweets)
        game.choose(.large)
        game.tapShelf(.fridge)
        game.choose(.water)
        game.goToCashier()
    }, onExit: {})
    .frame(width: L5.size.width, height: L5.size.height)
    .environment(\.layoutDirection, .leftToRight)
}

#Preview("استلمنا الكيس", traits: .landscapeLeft) {
    Level5Screen(viewModel: .preview { game in
        game.tapShelf(.sweets)
        game.choose(.large)
        game.tapShelf(.fridge)
        game.choose(.water)
        game.goToCashier()
        game.paymentPlan.forEach { game.pay($0) }
        game.takeBag()
    }, onExit: {})
    .frame(width: L5.size.width, height: L5.size.height)
    .environment(\.layoutDirection, .leftToRight)
}
