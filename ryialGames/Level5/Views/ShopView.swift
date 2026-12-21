import SwiftUI

/// شاشة البقالة: الرفوف وقائمة المشتريات والمجموع.
struct ShopView: View {
    @ObservedObject var viewModel: Level5ViewModel

    var body: some View {
        ZStack {
            ShopBackground(floorY: 595.1)
            awning
            ForEach(BasketGame.Shelf.allCases, id: \.self) { shelf in
                ShelfButton(shelf: shelf, highlighted: viewModel.isHighlighted(shelf)) {
                    viewModel.tapShelf(shelf)
                }
            }
            shoppingList
            totalCard
            if viewModel.isListComplete {
                promptBar.place(640, 672, 516, 82)
                NextButton(title: "نروح للكاشير", highlighted: true) { viewModel.goToCashier() }
                    .place(100, 668, 500, 88)
            } else {
                promptBar.place(295, 672, 590, 82)
            }
        }
    }

    private var awning: some View {
        ZStack {
            Rectangle().fill(L5.light).place(0, 0, 1180, 112)
            Rectangle().fill(L5.mid).place(0, 112, 1180, 22)
            ForEach(0..<53, id: \.self) { i in
                PolyLine(points: [CGPoint(x: 0.5, y: 0), CGPoint(x: 1, y: 0.5),
                                  CGPoint(x: 0.5, y: 1), CGPoint(x: 0, y: 0.5)], closed: true)
                    .fill(Color.white)
                    .place(1.5 + CGFloat(i) * 22.264, 114, 19.4, 18)
            }
        }
    }

    private var shoppingList: some View {
        ZStack {
            RaisedCard(radius: 28).place(24, 222, 212, 284)
            L5Text("نشتري", 23).place(159, 234, 66, 35)
            ForEach(viewModel.shoppingRows) { row in
                listRow(row, y: row.item == .chips ? 278 : 382)
            }
        }
    }

    private func listRow(_ row: ShoppingRow, y: CGFloat) -> some View {
        ZStack {
            L5Image(row.imageName).place(35, y, row.item == .chips ? 61 : 68, 88)
            L5Text(row.name, 23).place(104, y + 26, 67, 35)
            ZStack {
                Circle().fill(row.isDone ? L5.greenFill : Color.white)
                if row.isDone {
                    Circle().line(L5.greenLine, 4)
                    PolyLine.check.line(L5.green, 3.9).frame(width: 15, height: 10)
                } else {
                    Circle().line(L5.light, 4, dash: [8, 6])
                }
            }
            .place(180, y + 24, 40, 40)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.accessibilityText)
    }

    private var totalCard: some View {
        ZStack {
            RaisedCard(radius: 28)
            VStack(alignment: .trailing, spacing: -3) {
                L5Text("المجموع", 19, bold: false, color: L5.ink.opacity(0.72))
                L5Text(viewModel.totalText, 34)
            }
            .padding(.trailing, 15)
            .frame(width: 212, alignment: .trailing)
        }
        .place(24, 522, 212, 100)
    }

    private var promptBar: some View {
        ZStack {
            RaisedCard(radius: 41)
            HStack(spacing: 13) {
                L5Text(viewModel.shoppingPrompt, 30)
                ZStack {
                    Circle().fill(L5.wallLine)
                    L5Image("girl_avatar").frame(width: 62, height: 66).offset(y: 3)
                }
                .frame(width: 66, height: 66)
                .clipShape(Circle())
            }
            .padding(.trailing, 8)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}
