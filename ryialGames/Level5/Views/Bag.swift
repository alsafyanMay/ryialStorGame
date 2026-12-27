import SwiftUI

/// الكيس من قدام.
struct BagFront: View {
    var body: some View {
        ZStack {
            PolyLine(points: [CGPoint(x: 0.0667, y: 0), CGPoint(x: 0.9333, y: 0),
                              CGPoint(x: 1, y: 1), CGPoint(x: 0, y: 1)], closed: true).fill(L5.mid)
            Rectangle().fill(Color(l5: 0x8F6BB0)).place(11.5, 0, 157, 12)
            Circle().fill(Color.white).place(54, 42, 72, 72)
            Star().fill(L5.gold).place(71, 59, 37, 35)
        }
    }
}

nonisolated struct BagHandle: Shape {
    func path(in r: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * r.width, y: r.minY + y * r.height) }
        var path = Path()
        path.move(to: p(0, 1))
        path.addLine(to: p(0, 0.645))
        path.addCurve(to: p(0.5, 0), control1: p(0, 0.289), control2: p(0.224, 0))
        path.addCurve(to: p(1, 0.645), control1: p(0.776, 0), control2: p(1, 0.289))
        path.addLine(to: p(1, 1))
        return path
    }
}
