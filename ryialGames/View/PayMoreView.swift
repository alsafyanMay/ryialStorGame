//
//  PayMoreView.swift
//  ryialGames
//
//  المستوى ٣ «أغلى أو أرخص؟». المقاسات والحالات من ملف السكتش (1180×820)،
//  والأزرار والألوان نفس لعبة السلة (Level5/Views).
//

import SwiftData
import SwiftUI

struct PayMoreView: View {

    private let onBack: () -> Void
    /// خلصت كل الأسئلة، ومعها عدد النجوم.
    private let onCompleted: (Int) -> Void
    /// زر «المستوى التالي» في صفحة التحفيز.
    private let onNextLevel: () -> Void

    @Environment(\.modelContext) private var context
    @StateObject private var vm = PayMoreViewModel()
    /// كم مرة انضغط زر المساعدة.
    @State private var helpPresses = 0

    init(
        onBack: @escaping () -> Void = {},
        onCompleted: @escaping (Int) -> Void = { _ in },
        onNextLevel: @escaping () -> Void = {}
    ) {
        _ = Level5Fonts.registerOnce
        self.onBack = onBack
        self.onCompleted = onCompleted
        self.onNextLevel = onNextLevel
    }

    var body: some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / L5.size.width, geometry.size.height / L5.size.height)

            ZStack {
                L5.wall

                screen
                    .frame(width: L5.size.width, height: L5.size.height)
                    .scaleEffect(scale)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)

                // بعد آخر سؤال: صفحة التحفيز
                if vm.showFinished {
                    GameRewardView(
                        message: "عرفنا الأرخص",
                        stars: vm.stars,
                        onHome: onBack,
                        onPlayAgain: { vm.restartGame() },
                        onNextLevel: onNextLevel
                    )
                }
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.light)
        // الإحداثيات من التصميم، فما نبيها تنقلب. كل نص يرجع لليمين داخل L5Text.
        .environment(\.layoutDirection, .leftToRight)
        .onChange(of: vm.showFinished) { _, isFinished in
            if isFinished { onCompleted(vm.stars) }
        }
        .onAppear { say("Q") }
        .onChange(of: vm.currentQuestion) { say("Q") }
        .onChange(of: vm.selectedProduct) { _, product in
            if product != nil { say(vm.showCorrect ? "correct" : "uncorrect") }
        }
        .onDisappear {
            vm.stopSpeaking()
            VoicePlayer.shared.stop(ifKeyStartsWith: "what-is-the-chapest")
        }
    }

    /// أصوات المستوى من `SeedData`: السؤال Q، والصح correct، والغلط uncorrect.
    private func say(_ part: String) {
        vm.stopSpeaking()
        VoicePlayer.shared.play(key: "what-is-the-chapest-\(part)", context: context)
    }

    /// زر السماعة: السؤال مسجّل، والتلميح بعد الغلط يقرأه الجهاز لأن أرقامه تتغير.
    private func repeatPrompt() {
        if vm.showsHint && !vm.showCorrect {
            VoicePlayer.shared.stop()
            vm.speakPrompt()
        } else {
            say("Q")
        }
    }

    private var screen: some View {
        ZStack {
            background
            topBar
            questionBubble
            ForEach(Array(vm.products.enumerated()), id: \.element.id) { index, product in
                productCard(product).place(index == 0 ? 210 : 610, 216, 360, 400)
            }
            if vm.showCorrect {
                correctPill.place(26, 122, 326, 60)
                NextButton(title: "التالي", fontSize: 28) { vm.nextQuestion() }
                    .helpHint(helpPresses)
                    .place(390, 704, 400, 80)
            } else {
                L5Text("اضغط على الأرخص", 30, color: .white).place(390, 712, 400, 45)
            }
            if vm.showWrong { retryPopup }
        }
    }

    // MARK: - الخلفية

    private var background: some View {
        ZStack {
            // تكملة الألوان على الجنبين وفوق وتحت في الآيبادات الثانية
            Rectangle().fill(L5.cloud).place(-400, -400, 1980, 520)
            Rectangle().fill(L5.mid).place(-400, 640, 1980, 600)
            Rectangle().fill(L5.deep).place(-400, 658, 1980, 600)
            Rectangle().fill(L5.wall).place(0, 0, 1180, 820)
            PayMoreCloud().fill(L5.cloud).place(0, 0, 1180, 150)
            Hill().fill(L5.mid).place(0, 595, 1180, 225)
            Hill().fill(L5.deep).place(0, 613, 1180, 207)
        }
    }

    // MARK: - الشريط اللي فوق

    private var topBar: some View {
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
                    // السؤال الأول على اليمين
                    HStack(spacing: 7) {
                        ForEach(Array(vm.questions.indices.reversed()), id: \.self) { index in
                            Capsule()
                                .fill(index <= vm.currentQuestion ? L5.deep : L5.wallLine)
                                .frame(width: 26, height: 9)
                        }
                    }
                    L5Text(Level.title(order: 3), 25)
                }
            }
            .place(380, 30, 420, 60)

            Button { repeatPrompt() } label: {
                ZStack {
                    L5Card(radius: 26)
                    Image(systemName: "speaker.wave.2")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(L5.deep)
                }
            }
            .buttonStyle(PressStyle())
            .place(88, 34, 52, 52)
            .accessibilityLabel("اسمع السؤال")

            Button { helpPresses += 1 } label: {
                ZStack {
                    L5Card(radius: 26)
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(L5.deep)
                }
            }
            .buttonStyle(PressStyle())
            .place(24, 34, 52, 52)
            .accessibilityLabel("مساعدة")
        }
    }

    private var questionBubble: some View {
        ZStack {
            L5Card(radius: 41)
            HStack(spacing: 13) {
                L5Text(vm.prompt, 27)
                ZStack {
                    Circle().fill(L5.wallLine)
                    L5Image("girl_avatar").frame(width: 62, height: 66).offset(y: 3)
                }
                .frame(width: 66, height: 66)
                .clipShape(Circle())
            }
            .padding(.trailing, 8)
            .frame(width: 456, alignment: .trailing)
        }
        .place(700, 112, 456, 82)
    }

    // MARK: - المنتجات

    private func productCard(_ product: CompareProduct) -> some View {
        let isCheapest = product.id == vm.question.correctAnswer
        let isCorrect = vm.showCorrect && isCheapest
        /// بعد الغلط: الأرخص بإطار ذهبي، والثاني باهت وما ينضغط.
        let isHint = vm.showsHint && !vm.showCorrect
        let isFaded = isHint && !isCheapest

        return Button { vm.selectProduct(product.id) } label: {
            ZStack {
                L5Card(radius: 28, highlighted: isHint && isCheapest)
                if isCorrect {
                    RoundedRectangle(cornerRadius: 24.5).line(L5.greenLine, 7).padding(3.5)
                }
                CatalogImage(product.imageName).place(20, 26, 320, 166)
                L5Text(product.name, 26).place(0, 200, 360, 39)
                HStack(alignment: .firstTextBaseline, spacing: 9) {
                    L5Text("ريال", 26)
                    L5Text(BasketTexts.number(product.price), 44)
                }
                .place(0, 234, 360, 66)
                coins(product.price).place(0, 298, 360, 84)
                if isCorrect { checkBadge.place(318, -18, 55, 55) }
            }
            .frame(width: 360, height: 400)
        }
        .buttonStyle(PressStyle())
        .helpHint(helpPresses, isTarget: isCheapest && !vm.showCorrect, radius: 28)
        .opacity(isFaded ? 0.38 : 1)
        .allowsHitTesting(!vm.showCorrect && !isFaded)
        .accessibilityLabel("\(product.name)، \(BasketTexts.riyal(product.price))")
    }

    /// ريالات السعر، كل ٥ في صف. الحجم واحد في البطاقتين عشان المقارنة تكون واضحة.
    private func coins(_ count: Int) -> some View {
        let size: CGFloat = vm.products.contains { $0.price > 5 } ? 40 : 52
        return VStack(spacing: 4) {
            ForEach(Array(stride(from: 0, to: count, by: 5)), id: \.self) { start in
                HStack(spacing: 6) {
                    ForEach(start..<min(start + 5, count), id: \.self) { _ in
                        L5Image("coin_1").frame(width: size, height: size)
                    }
                }
            }
        }
    }

    private var checkBadge: some View {
        ZStack {
            Circle().fill(Color.white)
            Circle().fill(L5.green).padding(5)
            PolyLine.check.line(.white, 6).frame(width: 23, height: 16)
        }
    }

    private var correctPill: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30).fill(L5.greenFill)
            RoundedRectangle(cornerRadius: 28).line(L5.greenLine, 4).padding(2)
            HStack(spacing: 14) {
                L5Text(vm.correctMessage, 26, color: L5.green)
                PolyLine.check.line(L5.green, 4.5).frame(width: 19, height: 13)
            }
        }
    }

    // MARK: - نجرب مرة ثانية

    private var retryPopup: some View {
        ZStack {
            PopupDim()
            L5Card(radius: 40, shadow: L5.light, depth: 8).place(290, 170, 600, 510)
            Circle().fill(Color.white).place(510, 120, 160, 160)
            ZStack {
                Circle().fill(L5.wallLine)
                L5Image("girl_avatar").frame(width: 150, height: 160).offset(y: 14)
            }
            .frame(width: 144, height: 144)
            .clipShape(Circle())
            .place(518, 128, 144, 144)
            L5Text("قريب! نجرب مرة ثانية", 36).place(290, 292, 600, 54)
            comparison.place(290, 368, 600, 140)
            L5Text("الأرخص هو اللي ريالاته أقل", 23, bold: false, color: L5.ink.opacity(0.72))
                .place(290, 515, 600, 35)
            Button { vm.retry() } label: {
                ZStack {
                    L5Card(radius: 26, fill: L5.gold, shadow: L5.goldShadow, depth: 6)
                    HStack(spacing: 14) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(L5.goldInk)
                        L5Text("نجرب", 28, color: L5.goldInk)
                    }
                }
            }
            .buttonStyle(PressStyle())
            .place(420, 566, 340, 76)
            .accessibilityLabel("نجرب")
        }
    }

    /// «٣ أو ٥» وجنب كل رقم منتجه، تنقرأ من اليمين.
    private var comparison: some View {
        let right = vm.products[0]
        let left = vm.products[1]
        return ZStack {
            CatalogImage(left.imageName).place(102, 0, 116, 140)
            L5Text(BasketTexts.number(left.price), 54).place(218, 30, 62, 81)
            L5Text("أو", 40, color: L5.mid).place(284, 40, 56, 60)
            L5Text(BasketTexts.number(right.price), 54).place(344, 30, 62, 81)
            CatalogImage(right.imageName).place(408, 0, 116, 140)
        }
        .frame(width: 600, height: 140)
    }
}

/// الموجة الفاتحة فوق.
nonisolated struct PayMoreCloud: Shape {
    func path(in rect: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.width * x, y: rect.height * y) }
        var path = Path()
        path.move(to: p(0, 0))
        path.addLine(to: p(1, 0))
        path.addLine(to: p(1, 1))
        path.addCurve(to: p(0.5254, 0.8667), control1: p(0.8418, 0.7333), control2: p(0.6836, 0.6889))
        path.addCurve(to: p(0, 0.8), control1: p(0.3672, 1.0444), control2: p(0.1921, 1.0222))
        path.closeSubpath()
        return path
    }
}

private extension L5 {
    static let cloud = Color(l5: 0xEFE9F6)
}

#Preview("أغلى أو أرخص", traits: .landscapeLeft) {
    PayMoreView()
}
