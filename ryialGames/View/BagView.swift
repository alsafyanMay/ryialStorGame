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
            ForEach(Array(viewModel.itemImages.enumerated()), id: \.offset) { index, image in
                // نفس الارتفاع من فوق عشان يبان كل منتج من الكيس
                CatalogImage(image == "l5_nova_water" ? "l5_bag_water" : image, standing: true)
                    .frame(width: slots[index].width, height: 152, alignment: .top)
                    .place(slots[index].x, 388, slots[index].width, 152)
            }
            BagFront().place(600, 440, 180, 148)
            L5Image("girl").place(864, 440, 232, 572)
            L5Card(radius: 28).place(330, 116, 330, 78)
            L5Text("تفضلي، شكرًا!", 29).place(330, 116, 330, 78)
            paidBadge
            NextButton(title: viewModel.nextTitle) { viewModel.finish() }
                .helpHint(viewModel.helpPresses)
                .place(200, 686, 460, 84)
        }
    }

    /// مكان كل غرض داخل الكيس حسب عددهم.
    private var slots: [(x: CGFloat, width: CGFloat)] {
        switch viewModel.itemImages.count {
        case 1: return [(640, 100)]
        case 2: return [(606, 100), (690, 76)]
        default: return [(614, 60), (662, 60), (711, 56)]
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
