import SwiftData
import SwiftUI

struct CountGameView: View {
    /// خلصت اللعبة، ومعها عدد النجوم.
    var onCompleted: (Int) -> Void = { _ in }
    /// زر «المستوى التالي» في صفحة التحفيز.
    var onNextLevel: () -> Void = {}

    @State private var viewModel = CountGameViewModel()
    @State private var speech = SpeechPlayer()
    /// كم مرة انضغط زر المساعدة.
    @State private var helpPresses = 0
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    var body: some View {
            ZStack {
                stripedBackground
                bottomWave

                VStack(spacing: 16) {
                    topBar
                        .padding(.horizontal, 28)
                        .padding(.top, 16)

                    
                    promptRow
                        .padding(.horizontal, 28)

                    Spacer()

                    shelfBox
                        .padding(.horizontal, 32)

                    Spacer()

                    // ← الجزء 3: كم العدد؟ + أزرار الخيارات / التالي
                    bottomAnswersRow
                        .padding(.horizontal, 32)
                        .padding(.bottom, 18)
                }
                if viewModel.showRetryModal {
                                retryModal
                                    .transition(.opacity)
                            }

                // بعد آخر سؤال: صفحة التحفيز
                if viewModel.isStageComplete {
                    GameRewardView(message: "عدّينا كل العلب",
                                   stars: viewModel.stars,
                                   onHome: { dismiss() },
                                   onPlayAgain: { viewModel = CountGameViewModel() },
                                   onNextLevel: {
                                       onNextLevel()
                                       dismiss()
                                   })
                        .transition(.opacity)
                }
            }
            .onChange(of: viewModel.isStageComplete) { _, isComplete in
                if isComplete { onCompleted(viewModel.stars) }
            }
            .onChange(of: viewModel.isCorrect) { _, isCorrect in
                if isCorrect { say("correct") }
            }
            .onChange(of: viewModel.showRetryModal) { _, isShown in
                if isShown { say("uncorrect") }
            }
            .onDisappear {
                speech.stop()
                VoicePlayer.shared.stop(ifKeyStartsWith: "count-")
            }
            .environment(\.layoutDirection, .rightToLeft)
        }

    // MARK: - الخلفية المخططة
    private var stripedBackground: some View {
        Color(red: 230/255, green: 219/255, blue: 244/255)
            .overlay {
                Canvas { context, size in
                    let spacing: CGFloat = 95
                    var x: CGFloat = spacing
                    while x < size.width {
                        var path = Path()
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                        context.stroke(
                            path,
                            with: .color(Color(red: 196/255, green: 179/255, blue: 222/255).opacity(0.55)),
                            lineWidth: 2
                        )
                        x += spacing
                    }
                }
            }
            .ignoresSafeArea()
    }

    // MARK: - الموجة السفلية
    private var bottomWave: some View {
        VStack {
            Spacer()
            ZStack(alignment: .bottom) {
                WaveShape(topInset: 0)
                    .fill(Color(red: 123/255, green: 94/255, blue: 163/255))
                WaveShape(topInset: 18)
                    .fill(Color(red: 74/255, green: 46/255, blue: 111/255))
            }
            .frame(height: 220)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    // MARK: - الشريط العلوي
        private var topBar: some View {
            ZStack {
                // كبسولة العنوان والشرطات بالمنتصف تماماً
                HStack(spacing: 16) {
                    Text(Level.title(order: 1))
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))

                    HStack(spacing: 6) {
                        ForEach(0..<viewModel.questions.count, id: \.self) { index in
                            Capsule()
                                .fill(index <= viewModel.currentIndex
                                      ? Color(red: 74/255, green: 46/255, blue: 111/255)
                                      : Color(red: 221/255, green: 211/255, blue: 236/255))
                                .frame(width: 24, height: 7)
                        }                    }
                }
                .padding(.horizontal, 48)
                .frame(minWidth: 340, minHeight: 52)
                .background {
                    ZStack {
                        Capsule()
                            .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                            .offset(y: 3)
                        Capsule()
                            .fill(.white)
                    }
                }

                // زر الرجوع (يمين) وزري الصوت والمساعدة (يسار)
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .semibold))
                                .environment(\.layoutDirection, .leftToRight)
                            Text("رجوع")
                                .font(.system(size: 19, weight: .medium))
                        }
                        .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
                        .padding(.horizontal, 24)
                        .frame(minWidth: 112, minHeight: 46)
                        .background {
                            ZStack {
                                Capsule()
                                    .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                                    .offset(y: 3)
                                Capsule()
                                    .fill(.white)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    HStack(spacing: 10) {
                        Button {
                            playAudio()
                        } label: {
                            Image(systemName: "speaker.wave.2")
                                .font(.system(size: 19, weight: .medium))
                                .environment(\.layoutDirection, .leftToRight)
                                .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
                                .frame(width: 48, height: 48)
                                .background {
                                    ZStack {
                                        Circle()
                                            .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                                            .offset(y: 3)
                                        Circle()
                                            .fill(.white)
                                    }
                                }
                        }
                        .buttonStyle(.plain)

                        Button {
                            helpPresses += 1
                        } label: {
                            Image(systemName: "questionmark.circle")
                                .font(.system(size: 21, weight: .medium))
                                .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
                                .frame(width: 48, height: 48)
                                .background {
                                    ZStack {
                                        Circle()
                                            .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                                            .offset(y: 3)
                                        Circle()
                                            .fill(.white)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        private var guideAvatar: some View { LuluFace() }

        // MARK: - فقاعة الشخصية + شارة النجاح
        private var promptRow: some View {
            HStack {
                HStack(spacing: 12) {
                    guideAvatar
                        .frame(width: 48, height: 48)

                    Text(viewModel.promptText)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
                }
                .padding(.leading, 8)
                .padding(.trailing, 56)
                .frame(minWidth: 280, minHeight: 60, alignment: .leading)
                .background {
                    ZStack {
                        Capsule()
                            .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                            .offset(y: 3)
                        Capsule()
                            .fill(.white)
                    }
                }

                Spacer()

                if viewModel.isCorrect {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                        Text(viewModel.successText)
                            .font(.system(size: 19, weight: .medium))
                    }
                    .foregroundStyle(Color(red: 72/255, green: 103/255, blue: 54/255))
                    .padding(.horizontal, 28)
                    .frame(minHeight: 50)
                    .background(
                        Color(red: 234/255, green: 240/255, blue: 227/255),
                        in: Capsule()
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color(red: 121/255, green: 152/255, blue: 97/255), lineWidth: 2)
                    )
                }
            }
            .frame(minHeight: 64)
        }

        // MARK: - الرف والقوارير
        private var shelfBox: some View {
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(red: 241/255, green: 240/255, blue: 246/255))

                // لوح الرف السفلي (2.5D)
                VStack(spacing: 0) {
                    Capsule()
                        .fill(Color(red: 124/255, green: 96/255, blue: 157/255))
                        .frame(height: 12)
                    Rectangle()
                        .fill(Color(red: 179/255, green: 164/255, blue: 199/255))
                        .frame(height: 6)
                }
                .padding(.bottom, 5)

                HStack(spacing: 20) {
                    ForEach(0..<viewModel.totalItems, id: \.self) { index in
                        bottleSlot(at: index)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 21)
                .id(viewModel.currentQuestion.id)
            }
            .frame(maxWidth: 780)
            .frame(height: 280)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(14)
            .background(
                Color(red: 167/255, green: 142/255, blue: 198/255),
                in: RoundedRectangle(cornerRadius: 28)
            )
        }

        /// أول علبة ما انعدّت للحين، أو nil إذا خلص العد أو جاوب.
        private var nextUncounted: Int? {
            guard !viewModel.isCorrect else { return nil }
            return (0..<viewModel.totalItems).first { viewModel.countLabel(for: $0) == nil }
        }

        private func bottleSlot(at index: Int) -> some View {
            let label = viewModel.countLabel(for: index)

            return Button {
                withAnimation(.spring(duration: 0.25)) {
                    viewModel.countItem(at: index)
                }
            } label: {
                ZStack(alignment: .topLeading) {
                    Image(viewModel.currentQuestion.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 210)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)

                    if let label {
                        Text(label)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Color(red: 74/255, green: 46/255, blue: 111/255), in: Circle())
                            .overlay(Circle().stroke(.white, lineWidth: 2.5))
                            .padding(.top, 2)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(maxWidth: 145)
                .frame(height: 224)
                .overlay {
                    if label == nil {
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(
                                Color(red: 116/255, green: 74/255, blue: 148/255),
                                style: StrokeStyle(lineWidth: 2.5, dash: [6, 5])
                            )
                            .frame(width: 100)
                            .frame(maxHeight: .infinity)
                    }
                }
            }
            .buttonStyle(.plain)
            .helpHint(helpPresses, isTarget: index == nextUncounted, radius: 18)
        }
    // MARK: - السؤال وخيارات الإجابة وزر التالي
        private var bottomAnswersRow: some View {
            HStack(spacing: 24) {
                if viewModel.isCorrect {
                    optionButton(for: viewModel.correctAnswer)
                    nextButton
                } else {
                    Text("كم العدد؟")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(.white)
                        .padding(.trailing, 12)

                    ForEach(viewModel.options, id: \.self) { option in
                        optionButton(for: option)
                    }
                }
            }
            .frame(height: 112)
        }

        private func optionButton(for option: String) -> some View {
            let isCorrectSelected = viewModel.isCorrect && option == viewModel.correctAnswer
            let isMuted = viewModel.isGuidedRetry && option != viewModel.correctAnswer
            let isHighlighted = viewModel.isGuidedRetry && !viewModel.isCorrect && option == viewModel.correctAnswer

            let fillColor: Color = {
                if isCorrectSelected {
                    return Color(red: 234/255, green: 240/255, blue: 227/255)
                } else if isMuted {
                    return Color(red: 147/255, green: 131/255, blue: 170/255)
                } else {
                    return .white
                }
            }()

            let lipColor: Color = isMuted
                ? Color(red: 120/255, green: 104/255, blue: 144/255)
                : Color(red: 196/255, green: 179/255, blue: 222/255)

            let textColor: Color = {
                if isCorrectSelected {
                    return Color(red: 72/255, green: 103/255, blue: 54/255)
                } else if isMuted {
                    return Color(red: 58/255, green: 42/255, blue: 80/255)
                } else {
                    return Color(red: 34/255, green: 26/255, blue: 44/255)
                }
            }()

            return Button {
                withAnimation(.spring(duration: 0.25)) {
                    viewModel.selectAnswer(option)
                }
            } label: {
                Text(option)
                    .font(.system(size: 46, weight: .medium))
                    .foregroundStyle(textColor)
                    .frame(minWidth: 130, maxWidth: 196)
                    .frame(height: 104)
                    .background {
                        ZStack {
                            RoundedRectangle(cornerRadius: 24)
                                .fill(lipColor)
                                .offset(y: 6)
                            RoundedRectangle(cornerRadius: 24)
                                .fill(fillColor)
                        }
                    }
                    .overlay {
                        if isCorrectSelected {
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(Color(red: 121/255, green: 152/255, blue: 97/255), lineWidth: 5)
                        } else if isHighlighted {
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(Color(red: 204/255, green: 163/255, blue: 78/255), lineWidth: 6)
                        }
                    }
                    .overlay(alignment: .topLeading) {
                        if isCorrectSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 50, height: 50)
                                .background(Color(red: 61/255, green: 90/255, blue: 48/255), in: Circle())
                                .overlay(Circle().stroke(.white, lineWidth: 3.5))
                                .offset(x: 16, y: -16)
                        }
                    }
            }
            .buttonStyle(.plain)
            .helpHint(helpPresses, isTarget: viewModel.isCountingComplete && !viewModel.isCorrect && option == viewModel.correctAnswer, radius: 24)
            .disabled(isMuted || viewModel.isCorrect)
        }

        private var nextButton: some View {
            Button {
 
            // الانتقال للسؤال التالي لاحقاً
                withAnimation(.spring(duration: 0.25)) {
                    viewModel.nextQuestion()
                }
            } label: {
                HStack(spacing: 12) {
                    Text(viewModel.isLastQuestion ? "إنهاء" : "التالي")
                        .font(.system(size: 28, weight: .medium))
                    Image(systemName: "chevron.left")
                        .font(.system(size: 22, weight: .semibold))
                        .environment(\.layoutDirection, .leftToRight)
                }
                .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
                .frame(maxWidth: 400)
                .frame(height: 104)
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color(red: 196/255, green: 179/255, blue: 222/255))
                            .offset(y: 6)
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.white)
                    }
                }
            }
            .buttonStyle(.plain)
            .helpHint(helpPresses, radius: 24)
        }

        // MARK: - نافذة المحاولة الثانية
        private var retryModal: some View {
            ZStack {
                Color(red: 40/255, green: 24/255, blue: 62/255)
                    .opacity(0.45)
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    Text("قريب! نجرب مرة ثانية")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))

                    HStack(spacing: 14) {
                        ForEach(0..<viewModel.totalItems, id: \.self) { _ in
                            Image(viewModel.currentQuestion.imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 68)
                                .frame(height: 112)
                        }
                    }

                    Text("نعدّ العلب وحدة وحدة")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(Color(red: 90/255, green: 82/255, blue: 102/255))

                    Button {
                        withAnimation(.spring(duration: 0.25)) {
                            viewModel.dismissRetryModal()
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Text("نجرب")
                                .font(.system(size: 24, weight: .medium))
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 22, weight: .semibold))
                                .environment(\.layoutDirection, .leftToRight)
                        }
                        .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
                        .frame(maxWidth: 320)
                        .frame(height: 74)
                        .background {
                            ZStack {
                                RoundedRectangle(cornerRadius: 22)
                                    .fill(Color(red: 170/255, green: 132/255, blue: 56/255))
                                    .offset(y: 4)
                                RoundedRectangle(cornerRadius: 22)
                                    .fill(Color(red: 204/255, green: 163/255, blue: 78/255))
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
                .padding(.horizontal, 44)
                .padding(.top, 78)
                .padding(.bottom, 36)
                .frame(maxWidth: 500)
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: 32)
                            .fill(Color(red: 167/255, green: 142/255, blue: 198/255))
                            .offset(x: 20)
                        RoundedRectangle(cornerRadius: 32)
                            .fill(.white)
                    }
                }
                .overlay(alignment: .top) {
                    guideAvatar
                        .frame(width: 120, height: 120)
                        .overlay(Circle().stroke(.white, lineWidth: 6))
                        .offset(y: -60)
                }
                .padding(.top, 40)
                .padding(.horizontal, 36)
            }
        }
    
    /// أصوات المستوى من `SeedData`: الصح correct، والغلط uncorrect.
    private func say(_ part: String) {
        speech.stop()
        VoicePlayer.shared.play(key: "count-\(part)", context: context)
    }

    /// زر السماعة: كلام المستوى ما له تسجيل، فيقرأه الجهاز.
    private func playAudio() {
        VoicePlayer.shared.stop()
        speech.speak(viewModel.promptText)
    }
}

// MARK: - شكل الموجة السفلية
struct WaveShape: Shape {
    var topInset: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 46 + topInset))
        path.addCurve(
            to: CGPoint(x: w * 0.55, y: 50 + topInset),
            control1: CGPoint(x: w * 0.20, y: 10 + topInset),
            control2: CGPoint(x: w * 0.35, y: 48 + topInset)
        )
        path.addCurve(
            to: CGPoint(x: w, y: 30 + topInset),
            control1: CGPoint(x: w * 0.75, y: 52 + topInset),
            control2: CGPoint(x: w * 0.88, y: 6 + topInset)
        )
        path.addLine(to: CGPoint(x: w, y: h))
        path.addLine(to: CGPoint(x: 0, y: h))
        path.closeSubpath()
        return path
    }
}

#Preview("أفقي", traits: .landscapeLeft) {
    CountGameView()
}

#Preview("عمودي", traits: .portrait) {
    CountGameView()
}
