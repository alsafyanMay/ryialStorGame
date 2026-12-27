import SwiftUI

/// خانة دفع واحدة.
struct PaymentSlotView: View {
    let slot: PaymentSlot

    var body: some View {
        ZStack {
            box
            CatalogImage(slot.money.image)
                .frame(maxWidth: slot.money.isNote ? 248 : 120, maxHeight: 120)
                .opacity(slot.state == .paid ? 1 : 0.38)
            if slot.state == .paid {
                ZStack {
                    Circle().fill(L5.green)
                    PolyLine.check.line(.white, 4.7).frame(width: 16, height: 11)
                }
                .frame(width: 50, height: 50)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .offset(x: 16, y: -16)
            } else if slot.isExtra {
                ZStack {
                    Capsule().fill(L5.gold)
                    L5Text("+١", 26, color: L5.goldInk)
                }
                .frame(width: 62, height: 42)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .offset(x: 14, y: -16)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(slot.accessibilityText)
    }

    @ViewBuilder private var box: some View {
        switch slot.state {
        case .paid:
            RoundedRectangle(cornerRadius: 23).fill(L5.greenFill).padding(3)
            RoundedRectangle(cornerRadius: 23).line(L5.greenLine, 6).padding(3)
        case .current:
            RoundedRectangle(cornerRadius: 22.5).line(L5.mid, 7, dash: [14, 10.5]).padding(3.5)
        case .waiting:
            RoundedRectangle(cornerRadius: 24).fill(L5.page).padding(2)
            RoundedRectangle(cornerRadius: 24).line(L5.light, 4, dash: [8, 6]).padding(2)
        }
    }
}

/// طاولة الكاشير.
struct CounterTable: View {
    let topY: CGFloat
    let slabHeight: CGFloat
    let shoulder: CGFloat
    let edge: CGFloat
    let lip: CGFloat

    var body: some View {
        let slabY = topY + 6
        let s = shoulder / slabHeight
        ZStack {
            Rectangle().fill(L5.wall).place(0, slabY, 1180, 70)
            PolyLine(points: [CGPoint(x: 0.0288, y: 0), CGPoint(x: 0.9712, y: 0), CGPoint(x: 1, y: s),
                              CGPoint(x: 1, y: 1), CGPoint(x: 0, y: 1), CGPoint(x: 0, y: s)], closed: true)
                .fill(L5.counter)
                .place(0, slabY, 1180, slabHeight)
            RoundedRectangle(cornerRadius: 5).fill(L5.light).place(34, topY, 1112, 12)
            Rectangle().fill(L5.light).place(0, slabY + slabHeight, 1180, edge)
            Rectangle().fill(L5.mid).place(0, slabY + slabHeight + edge, 1180, lip)
        }
    }
}

/// شاشة جهاز الكاشير.
struct Register<Content: View>: View {
    let x: CGFloat
    let y: CGFloat
    /// طول زيادة لعمود الشاشة.
    var extraStand: CGFloat = 0
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            Ellipse().fill(L5.mid.opacity(0.35)).place(x + 8, y + 141 + extraStand, 175, 18)
            RoundedRectangle(cornerRadius: 8).fill(L5.darkest).place(x + 22, y + 130 + extraStand, 144, 20)
            Rectangle().fill(L5.darkest).place(x + 82, y + 92, 26, 42 + extraStand)
            RoundedRectangle(cornerRadius: 12).fill(L5.deep).place(x, y, 190, 96)
            RoundedRectangle(cornerRadius: 6).fill(Color.white).place(x + 12, y + 12, 166, 72)
            content().place(x + 12, y + 12, 166, 72)
        }
    }
}
