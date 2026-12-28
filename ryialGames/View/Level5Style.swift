import SwiftUI

extension Color {
    init(l5 hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

/// ألوان التصميم.
enum L5 {
    static let deep = Color(l5: 0x4A2E6F)
    static let darkest = Color(l5: 0x38215A)
    static let mid = Color(l5: 0x7B549C)
    static let light = Color(l5: 0xA98BC9)
    static let wall = Color(l5: 0xE3D8F0)
    static let wallLine = Color(l5: 0xD9CCEA)
    static let counter = Color(l5: 0xCDB8E6)
    static let softShadow = Color(l5: 0xCBBBE0)
    static let tint = Color(l5: 0xF1ECF7)
    static let page = Color(l5: 0xF6F4F8)
    static let ink = Color(l5: 0x221A2C)
    static let gold = Color(l5: 0xC9A24A)
    static let goldShadow = Color(l5: 0xA07D2F)
    static let goldInk = Color(l5: 0x3B2E10)
    static let greenFill = Color(l5: 0xE9F0E6)
    static let greenLine = Color(l5: 0x7E9A72)
    static let green = Color(l5: 0x46603C)

    /// مقاس شاشة التصميم (آيباد ١١ بوصة بالعرض).
    static let size = CGSize(width: 1180, height: 820)
}

extension View {
    /// يحط العنصر بنفس إحداثيات Sketch: x و y لأعلى اليسار.
    func place(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> some View {
        frame(width: width, height: height).position(x: x + width / 2, y: y + height / 2)
    }
}

/// نص عربي بخط التصميم.
struct L5Text: View {
    let text: String
    let size: CGFloat
    var bold = true
    var color = L5.ink

    init(_ text: String, _ size: CGFloat, bold: Bool = true, color: Color = L5.ink) {
        self.text = text
        self.size = size
        self.bold = bold
        self.color = color
    }

    var body: some View {
        Text(text)
            .font(.custom(bold ? "IBMPlexSansArabic-Bold" : "IBMPlexSansArabic-Regular", fixedSize: size))
            .foregroundColor(color)
            .lineLimit(1)
            .fixedSize()
            .environment(\.layoutDirection, .rightToLeft)
    }
}

struct L5Image: View {
    let name: String
    init(_ name: String) { self.name = name }

    var body: some View {
        Image("l5_" + name).resizable().scaledToFit()
    }
}

/// وجه لولو داخل دائرة، بأي مقاس نعطيه.
struct LuluFace: View {
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            ZStack {
                Circle().fill(L5.wallLine)
                L5Image("girl_avatar")
                    .frame(width: size * 0.94, height: size)
                    .offset(y: size * 0.05)
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// صورة منتج أو فلوس، اسمها كامل من الداتا بيس.
struct CatalogImage: View {
    let name: String
    /// المنتج العريض (زي كيت كات) يوقف بالطول عشان يبان في المكان الضيق.
    var standing = false

    init(_ name: String, standing: Bool = false) {
        self.name = name
        self.standing = standing
    }

    private static let wide = ["l5_kitkat", "l5_galaxy"]

    var body: some View {
        if name.isEmpty {
            // النافذة وهي تتقفل ما يكون لها صورة
            Color.clear
        } else if standing && Self.wide.contains(name) {
            GeometryReader { geo in
                Image(name).resizable().scaledToFit()
                    .frame(width: geo.size.height, height: geo.size.width)
                    .rotationEffect(.degrees(-90))
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
            }
        } else {
            Image(name).resizable().scaledToFit()
        }
    }
}

/// بطاقة لها حافة سفلية ملونة، نفس أزرار وبطاقات التصميم.
struct L5Card: View {
    let radius: CGFloat
    var fill = Color.white
    var shadow = L5.softShadow
    var depth: CGFloat = 4
    var highlighted = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: radius).fill(shadow).offset(y: depth)
            RoundedRectangle(cornerRadius: radius).fill(fill)
            if highlighted {
                RoundedRectangle(cornerRadius: radius - 3).stroke(L5.gold, lineWidth: 7).padding(3.5)
            }
        }
    }
}

/// الزر ينزل شوي لما ينضغط.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .offset(y: configuration.isPressed ? 4 : 0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// زر المساعدة: العنصر اللي مفروض ينضغط يهتز ويطلع حوله إطار ذهبي، نفس لعبة «ادفع بريال زيادة».
struct HelpHint: ViewModifier {
    /// يزيد واحد مع كل ضغطة على زر المساعدة.
    let presses: Int
    /// هذا العنصر اللي عليه الدور؟
    let isTarget: Bool
    let radius: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shakes = 0
    @State private var showsRing = false

    func body(content: Content) -> some View {
        content
            .overlay {
                if showsRing && isTarget {
                    RoundedRectangle(cornerRadius: radius)
                        .strokeBorder(L5.gold, lineWidth: 6)
                        .allowsHitTesting(false)
                }
            }
            .keyframeAnimator(initialValue: CGFloat.zero, trigger: reduceMotion ? 0 : shakes) { view, x in
                view.offset(x: x)
            } keyframes: { _ in
                KeyframeTrack {
                    CubicKeyframe(-6, duration: 0.12)
                    CubicKeyframe(6, duration: 0.16)
                    CubicKeyframe(-4, duration: 0.16)
                    CubicKeyframe(0, duration: 0.16)
                }
            }
            .sensoryFeedback(.impact(weight: .light), trigger: shakes)
            .onChange(of: presses) {
                if isTarget { shakes += 1 }
            }
            .task(id: shakes) {
                guard shakes > 0 else { return }
                showsRing = true
                try? await Task.sleep(for: .seconds(2.5))
                if !Task.isCancelled { showsRing = false }
            }
    }
}

extension View {
    func helpHint(_ presses: Int, isTarget: Bool = true, radius: CGFloat = 26) -> some View {
        modifier(HelpHint(presses: presses, isTarget: isTarget, radius: radius))
    }
}

/// خطوط بسيطة من نقاط بين 0 و 1.
nonisolated struct PolyLine: Shape {
    let points: [CGPoint]
    var closed = false

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for (i, p) in points.enumerated() {
            let q = CGPoint(x: rect.minX + p.x * rect.width, y: rect.minY + p.y * rect.height)
            if i == 0 { path.move(to: q) } else { path.addLine(to: q) }
        }
        if closed { path.closeSubpath() }
        return path
    }

    static let check = PolyLine(points: [CGPoint(x: 0, y: 0.526), CGPoint(x: 0.321, y: 1), CGPoint(x: 1, y: 0)])
    static let chevronRight = PolyLine(points: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0.5), CGPoint(x: 0, y: 1)])
    static let chevronLeft = PolyLine(points: [CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 0.5), CGPoint(x: 1, y: 1)])
    static let triangle = PolyLine(points: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0.5), CGPoint(x: 0, y: 1)], closed: true)
}

/// نجمة التصميم.
nonisolated struct Star: Shape {
    func path(in rect: CGRect) -> Path {
        let points: [(CGFloat, CGFloat)] = [
            (0.5, 0), (0.653, 0.333), (1, 0.383), (0.747, 0.639), (0.811, 1),
            (0.5, 0.828), (0.189, 1), (0.253, 0.639), (0, 0.383), (0.347, 0.333)]
        return PolyLine(points: points.map { CGPoint(x: $0.0, y: $0.1) }, closed: true).path(in: rect)
    }
}

extension Shape {
    func line(_ color: Color, _ width: CGFloat, dash: [CGFloat] = []) -> some View {
        stroke(color, style: StrokeStyle(lineWidth: width, lineCap: dash.isEmpty ? .round : .butt,
                                         lineJoin: .round, dash: dash))
    }
}
