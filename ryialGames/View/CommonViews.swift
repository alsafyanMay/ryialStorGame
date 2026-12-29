import SwiftUI

/// الشريط اللي فوق: رجوع، العنوان والتقدم، السماعة والمساعدة.
struct TopBar: View {
    let title: String
    /// نقاط المراحل، أو nil إذا ما نبيها.
    var stage: BasketGame.Stage?
    let onBack: () -> Void
    let onSpeak: () -> Void
    let onHelp: () -> Void

    var body: some View {
        ZStack {
            Button(action: onBack) {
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
                HStack(spacing: 15) {
                    if let stage {
                        // المرحلة الأولى على اليمين
                        HStack(spacing: 7) {
                            ForEach(BasketGame.Stage.allCases.reversed(), id: \.self) { dot in
                                Capsule()
                                    .fill(dot.rawValue <= stage.rawValue ? L5.deep : L5.wallLine)
                                    .frame(width: 36, height: 10)
                            }
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(BasketTexts.name(stage))
                    }
                    L5Text(title, 25)
                }
            }
            .place(380, 30, 420, 60)

            roundButton("questionmark.circle", label: "مساعدة", action: onHelp)
                .place(24, 34, 52, 52)
            roundButton("speaker.wave.2", label: "اسمع التعليمات", action: onSpeak)
                .place(88, 34, 52, 52)
        }
    }

    private func roundButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                L5Card(radius: 26)
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(L5.deep)
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}

/// التلال البنفسجية تحت الشاشة.
nonisolated struct Hill: Shape {
    func path(in rect: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.width * x, y: rect.minY + y) }
        var path = Path()
        path.move(to: p(0, 44.9))
        path.addCurve(to: p(0.355932, 32.9), control1: p(0.107345, 18.2), control2: p(0.225989, 14.2))
        path.addCurve(to: p(0.728814, 24.9), control1: p(0.485876, 51.6), control2: p(0.610169, 48.9))
        path.addCurve(to: p(1, 4.9), control1: p(0.847458, 0.9), control2: p(0.937853, -5.7))
        path.addLine(to: p(1, rect.height))
        path.addLine(to: p(0, rect.height))
        path.closeSubpath()
        return path
    }
}

/// جدار البقالة بخطوطه والأرضية.
struct ShopBackground: View {
    let floorY: CGFloat

    var body: some View {
        ZStack {
            Rectangle().fill(L5.wall).place(0, 0, 1180, 820)
            ForEach(1..<10, id: \.self) { i in
                Rectangle().fill(L5.wallLine).place(CGFloat(i) * 118 - 1.5, 0, 3, 640)
            }
            Hill().fill(L5.mid).place(0, floorY, 1180, 820 - floorY)
            Hill().fill(L5.deep).place(0, floorY + 18, 1180, 802 - floorY)
        }
    }
}

/// زر أبيض كبير بسهم، مثل «نروح للكاشير» و«التالي».
struct NextButton: View {
    let title: String
    var fontSize: CGFloat = 30
    var depth: CGFloat = 7
    var highlighted = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                L5Card(radius: 26, shadow: L5.light, depth: depth, highlighted: highlighted)
                HStack(spacing: 18) {
                    // السهم على يسار الكلمة
                    PolyLine.chevronLeft.line(L5.deep, 3.75).frame(width: 9, height: 18)
                    L5Text(title, fontSize, color: L5.deep)
                }
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(title)
    }
}
