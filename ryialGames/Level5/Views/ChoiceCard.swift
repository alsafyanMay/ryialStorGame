import SwiftUI

/// التعتيم ورا النوافذ، ويمنع الضغط على اللي تحته.
struct PopupDim: View {
    var body: some View {
        Rectangle().fill(L5.darkest.opacity(0.72)).place(-600, -600, 2380, 2020)
    }
}

/// نافذة الاختيار البيضاء: العنوان، زر الإغلاق، وخيارين.
struct ChoiceCard<Options: View>: View {
    let title: String
    let detail: String
    let onClose: () -> Void
    @ViewBuilder let options: () -> Options

    var body: some View {
        ZStack {
            RaisedCard(radius: 36, shadow: L5.light, depth: 8).place(200, 120, 780, 580)
            L5Text(title, 34).place(200, 146, 780, 51)
            Button { onClose() } label: {
                ZStack {
                    Circle().fill(L5.tint)
                    Image(systemName: "xmark")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(L5.deep)
                }
            }
            .buttonStyle(PressStyle())
            .place(228, 146, 52, 52)
            .accessibilityLabel("إغلاق")
            options()
            L5Text(detail, 24, bold: false, color: L5.ink.opacity(0.72))
                .place(200, 628, 780, 36)
        }
    }
}

/// بطاقة خيار واحد: صورة واسم وسعر.
struct ChoiceOption: View {
    let name: String
    let price: Int
    let image: String
    let imageHeight: CGFloat
    let x: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RaisedCard(radius: 26, fill: L5.tint, shadow: L5.light, depth: 7)
                L5Image(image).place(20, 252 - imageHeight, 300, imageHeight)
                L5Text(name, 26).place(0, 252, 340, 39)
                HStack(alignment: .firstTextBaseline, spacing: 9) {
                    L5Text("ريال", 24)
                    L5Text(BasketTexts.number(price), 38)
                }
                .place(0, 288, 340, 57)
            }
            .frame(width: 340, height: 372)
        }
        .buttonStyle(PressStyle())
        .place(x, 226, 340, 372)
        .accessibilityLabel("\(name)، \(BasketTexts.riyal(price))")
    }
}
