import SwiftUI

/// نستلم الكيس بعد الدفع.
struct BagView: View {
    @ObservedObject var viewModel: Level5ViewModel

    var body: some View {
        ZStack {
            ShopBackground(floorY: 495.1)
            Ellipse().fill(L5.tint).place(420, 195, 340, 420)
            Circle().fill(L5.tint).place(750, 270, 360, 360)
            L5Image("cashier").place(440, 200, 250, 299)
            CounterTable(topY: 456, slabHeight: 184, shoulder: 62, edge: 12, lip: 22)
            Register(x: 120, y: 350, extraStand: 20) {
                PolyLine.check.line(L5.green, 8.4).frame(width: 33, height: 22)
            }
            Ellipse().fill(L5.mid.opacity(0.35)).place(594, 581, 192, 14)
            BagHandle().line(L5.darkest, 10).place(650, 378, 80, 62)
            PolyLine(points: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: 0.9615, y: 1),
                              CGPoint(x: 0.0385, y: 1)], closed: true)
                .fill(L5.darkest).place(612, 432, 156, 14)
            L5Image("lays_mango").place(609, 390, 103, 150)
            L5Image("bag_water").place(704, 388, 48, 152)
            BagFront().place(600, 440, 180, 148)
            L5Image("girl").place(864, 440, 232, 572)
            RaisedCard(radius: 28).place(330, 116, 330, 78)
            L5Text("تفضلي، شكرًا!", 29).place(330, 116, 330, 78)
            paidBadge
            NextButton(title: "التالي") { viewModel.finish() }.place(200, 686, 460, 84)
        }
    }

    private var paidBadge: some View {
        ZStack {
            Capsule().fill(L5.greenFill)
            Capsule().line(L5.greenLine, 4).padding(2)
            HStack(spacing: 13) {
                L5Text(viewModel.paidText, 26, color: L5.green)
                PolyLine.check.line(L5.green, 4.5).frame(width: 18, height: 12)
            }
        }
        .place(708, 114, 312, 60)
    }
}
