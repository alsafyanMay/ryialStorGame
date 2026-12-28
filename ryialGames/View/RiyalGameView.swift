//
//  RiyalGameView.swift
//  ryialGames
//
//  Created by Amal Alqahtani
//
//  المستوى ٢ «اعرف الريال». المقاسات من ملف السكتش (1180×820)،
//  والأزرار والألوان نفس لعبة السلة (Level5/Views).
//

import SwiftData
import SwiftUI

struct RiyalGameView: View {

    private let onBack: () -> Void
    /// خلصت كل الأسئلة، ومعها عدد النجوم.
    private let onCompleted: (Int) -> Void
    /// زر «المستوى التالي» في صفحة التحفيز.
    private let onNextLevel: () -> Void

    @Environment(\.modelContext) private var context
    @StateObject private var vm = RiyalGameViewModel()
    /// بعد الغلط يتلوّن الجواب الصح بالذهبي.
    @State private var showsHint = false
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

    private var isAnswered: Bool { vm.selectedAnswer == vm.question.correctAnswer }
    private var isCoin: Bool { vm.question.correctAnswer <= 2 }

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
                        message: "عرفنا الريالات كلها",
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
        .onChange(of: vm.currentQuestionIndex) { say("Q") }
        .onChange(of: vm.selectedAnswer) { _, answer in
            if answer != nil { say(isAnswered ? "correct" : "uncorrect") }
        }
        .onChange(of: vm.isSoundOn) { _, isOn in
            if isOn { say("Q") } else { VoicePlayer.shared.stop() }
        }
        .onDisappear { VoicePlayer.shared.stop(ifKeyStartsWith: "know-your-riyal") }
    }

    /// أصوات المستوى من `SeedData`: السؤال Q، والصح correct، والغلط uncorrect.
    private func say(_ part: String) {
        guard vm.isSoundOn else { return }
        VoicePlayer.shared.play(key: "know-your-riyal-\(part)", context: context)
    }

    private var screen: some View {
        ZStack {
            shop
            money
            topBar
            questionBubble
            answers
            if vm.showRetry { retryPopup }
        }
    }

    // MARK: - البقالة

    private var shop: some View {
        ZStack {
            ShopBackground(floorY: 560.1)
            shelf
            Ellipse().fill(L5.tint).place(400, 290, 380, 360)
            L5Image("cashier").place(476, 206, 232, 278)
            sides
            CounterTable(topY: 434, slabHeight: 194, shoulder: 65, edge: 12, lip: 22)
            register
        }
    }

    /// تكملة الطاولة والأرضية على الجنبين في الآيبادات الأعرض.
    private var sides: some View {
        ZStack {
            Rectangle().fill(L5.counter).place(-400, 505, 1980, 129)
            Rectangle().fill(L5.light).place(-400, 634, 1980, 12)
            Rectangle().fill(L5.mid).place(-400, 646, 1980, 22)
            Rectangle().fill(L5.deep).place(-400, 668, 1980, 600)
        }
    }

    private var shelf: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16).fill(L5.tint).place(60, 164, 250, 250)
            board.place(60, 278, 250, 25)
            board.place(60, 398, 250, 25)
            L5Image("shani").place(78, 187, 49, 92)
            L5Image("kinza_cola").place(146, 181, 38, 98)
            L5Image("nova_water").place(202, 175, 33, 104)
            L5Image("sun_cola").place(253, 181, 38, 98)
            L5Image("lays_mango").place(75, 313, 60, 86)
            L5Image("kinder_joy").place(149, 327, 53, 72)
            L5Image("oreo").place(218, 331, 78, 68)
        }
    }

    private var board: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 4).fill(L5.deep.opacity(0.35)).frame(height: 9).offset(y: 16)
            RoundedRectangle(cornerRadius: 5).fill(L5.mid).frame(height: 16)
        }
        .frame(width: 250, height: 25, alignment: .top)
    }

    /// شاشة الكاشير وعليها المبلغ.
    private var register: some View {
        ZStack {
            Ellipse().fill(L5.mid.opacity(0.35)).place(929, 477, 174, 52)
            RoundedRectangle(cornerRadius: 8).fill(L5.darkest).place(942, 478, 147, 35)
            Rectangle().fill(L5.darkest).place(996, 437, 41, 41)
            RoundedRectangle(cornerRadius: 12).fill(L5.deep).place(919, 292, 194, 152)
            RoundedRectangle(cornerRadius: 6).fill(Color.white).place(938, 313, 156, 110)
            L5Text(BasketTexts.riyal(vm.question.correctAnswer), 32).place(938, 313, 156, 110)
        }
    }

    private var money: some View {
        Image(vm.question.moneyImageName)
            .resizable()
            .scaledToFit()
            .shadow(color: L5.deep.opacity(0.3), radius: 0, y: 4)
            .place(420, 462, 340, 165)
            .accessibilityLabel(isCoin ? "عملة" : "ورقة")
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
                                .fill(index <= vm.currentQuestionIndex ? L5.deep : L5.wallLine)
                                .frame(width: 26, height: 9)
                        }
                    }
                    L5Text(Level.title(order: 2), 25)
                }
            }
            .place(380, 30, 420, 60)

            Button { vm.toggleSound() } label: {
                ZStack {
                    L5Card(radius: 26)
                    Image(systemName: vm.isSoundOn ? "speaker.wave.2" : "speaker.slash")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(L5.deep)
                }
            }
            .buttonStyle(PressStyle())
            .place(88, 34, 52, 52)
            .accessibilityLabel(vm.isSoundOn ? "نقفل الصوت" : "نفتح الصوت")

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
                L5Text(vm.question.question, 27)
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

    // MARK: - الأجوبة

    @ViewBuilder private var answers: some View {
        if isAnswered {
            correctCard.place(602, 690, 270, 100)
            NextButton(title: "التالي", fontSize: 28) {
                showsHint = false
                vm.nextQuestion()
            }
            .helpHint(helpPresses)
            .place(288, 690, 280, 100)
        } else {
            ForEach(Array(vm.displayedAnswers.enumerated()), id: \.element) { index, answer in
                answerButton(answer).place(index == 0 ? 610 : 300, 680, 270, 100)
            }
        }
    }

    private func answerButton(_ answer: Int) -> some View {
        Button { vm.checkAnswer(answer) } label: {
            ZStack {
                L5Card(radius: 26, shadow: L5.light, depth: 7,
                       highlighted: showsHint && answer == vm.question.correctAnswer)
                amount(answer, color: L5.ink)
            }
        }
        .buttonStyle(PressStyle())
        .helpHint(helpPresses, isTarget: answer == vm.question.correctAnswer)
        .accessibilityLabel(BasketTexts.riyal(answer))
    }

    private var correctCard: some View {
        ZStack {
            L5Card(radius: 26, fill: L5.greenFill, shadow: L5.light, depth: 7)
            RoundedRectangle(cornerRadius: 22.5).line(L5.greenLine, 7).padding(3.5)
            amount(vm.question.correctAnswer, color: L5.green)
            ZStack {
                Circle().fill(Color.white)
                Circle().fill(L5.green).padding(5)
                PolyLine.check.line(.white, 5.7).frame(width: 22, height: 15)
            }
            .frame(width: 55, height: 55)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .offset(x: 20, y: -22)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("صح! " + BasketTexts.riyal(vm.question.correctAnswer))
    }

    private func amount(_ value: Int, color: Color) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 9) {
            L5Text("ريال", 28, color: color)
            L5Text(BasketTexts.number(value), 44, color: color)
        }
    }

    // MARK: - نجرب مرة ثانية

    private var retryPopup: some View {
        ZStack {
            PopupDim()
            L5Card(radius: 40, shadow: L5.light, depth: 8).place(290, 175, 600, 510)
            Circle().fill(Color.white).place(510, 125, 160, 160)
            ZStack {
                Circle().fill(L5.wallLine)
                L5Image("girl_avatar").frame(width: 150, height: 160).offset(y: 14)
            }
            .frame(width: 144, height: 144)
            .clipShape(Circle())
            .place(518, 133, 144, 144)
            L5Text("قريب! نجرب مرة ثانية", 36).place(290, 297, 600, 54)
            Image(vm.question.moneyImageName).resizable().scaledToFit().place(440, 366, 300, 145)
            L5Text(isCoin ? "شوف الرقم اللي على العملة" : "شوف الرقم اللي على الورقة",
                   23, bold: false, color: L5.ink.opacity(0.72))
                .place(290, 520, 600, 35)
            Button {
                showsHint = true
                vm.retry()
            } label: {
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
            .place(420, 571, 340, 76)
            .accessibilityLabel("نجرب")
        }
    }
}

#Preview("اعرف الريال", traits: .landscapeLeft) {
    RiyalGameView()
}
