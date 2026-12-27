//
//  RiyalGameView.swift
//  ryialGames
//
//  Created by Amal Alqahtani on 14/07/1448 AH.
//

import SwiftUI

struct RiyalGameView: View {
    @StateObject private var vm = RiyalGameViewModel()

    private let purple = Color(
        red: 74/255,
        green: 46/255,
        blue: 111/255
    )

    private let lightPurple = Color(
        red: 227/255,
        green: 216/255,
        blue: 240/255
    )

    private let gold = Color(
        red: 202/255,
        green: 160/255,
        blue: 65/255
    )

    var body: some View {
        GeometryReader { geometry in

            let canvasWidth: CGFloat = 1024
            let canvasHeight: CGFloat = 768

            let scale = min(
                geometry.size.width / canvasWidth,
                geometry.size.height / canvasHeight
            )

            ZStack {
                Color.black

                ZStack {

                    // MARK: Background

                    Image("homeBackground")
                        .resizable()
                        .scaledToFill()
                        .frame(
                            width: canvasWidth,
                            height: canvasHeight
                        )
                        .clipped()

                    // MARK: Top Shelf Products

                    HStack(spacing: 9) {
                        productImage("juiceImage", width: 39, height: 76)
                        productImage("kinzaImage", width: 39, height: 76)
                        productImage("waterImage", width: 39, height: 76)
                        productImage("colaImage", width: 39, height: 76)
                    }
                    .rotationEffect(.degrees(-2))
                    .position(x: 140, y: 225)

                    // MARK: Bottom Shelf Products

                    HStack(spacing: 13) {
                        productImage("chipsImage", width: 50, height: 120)
                            .offset(y: -12)
                        productImage("kinderImage", width: 50, height: 55)
                        productImage("oreoImage", width: 70, height: 70)
                    }
                    .rotationEffect(.degrees(-2))
                    .position(x: 135, y: 345)

                    // MARK: Progress Bar

                    HStack(spacing: 10) {
                        ForEach(
                            0..<vm.questions.count,
                            id: \.self
                        ) { index in

                            Capsule()
                                .fill(
                                    index < vm.completedQuestions
                                    ? Color.green
                                    : lightPurple
                                )
                                .frame(width: 24, height: 9)
                        }

                        Text("اعرف الريال")
                            .font(.system(size: 23))
                            .foregroundColor(purple)
                    }
                    .padding(.horizontal, 20)
                    .frame(height: 58)
                    .background(.white)
                    .clipShape(Capsule())
                    .shadow(
                        color: purple.opacity(0.2),
                        radius: 2,
                        y: 4
                    )
                    .position(x: 512, y: 55)

                    // MARK: Help and Sound

                    HStack(spacing: 12) {

                        CircleButton(
                            icon: "questionmark.circle",
                            color: purple
                        ) {
                            vm.showHelp = true
                        }

                        CircleButton(
                            icon: vm.isSoundOn
                            ? "speaker.wave.2.fill"
                            : "speaker.slash.fill",
                            color: purple
                        ) {
                            vm.toggleSound()
                        }
                    }
                    .position(x: 90, y: 55)

                    // MARK: Back Button

                    Button {

                    } label: {

                        HStack(spacing: 12) {
                            Text("رجوع")
                            Image(systemName: "chevron.right")
                        }
                        .font(.system(size: 21))
                        .foregroundColor(purple)
                        .padding(.horizontal, 25)
                        .frame(height: 52)
                        .background(.white)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .position(x: 935, y: 55)

                    // MARK: Customer Question

                    HStack(spacing: 15) {

                        Text(vm.question.question)
                            .font(.system(size: 25))
                            .foregroundColor(purple)

                        Image("customerImage")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                    }
                    .padding(.horizontal, 15)
                    .frame(height: 75)
                    .background(.white)
                    .clipShape(Capsule())
                    .shadow(
                        color: purple.opacity(0.2),
                        radius: 3,
                        y: 4
                    )
                    .position(x: 760, y: 150)

                    // MARK: Seller

                    Image("sellerImage")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 230, height: 290)
                        .position(x: 510, y: 365)


                    // MARK: Desk and Computer

                    Image("deskImage")
                        .resizable()
                        .scaledToFit()
                        .frame(width: canvasWidth, height: 343)
                        .position(x: 512, y: 460)


                    // Amount shown on the computer screen

                    Text("\(amountText(vm.question.correctAnswer)) ريال")
                        .font(.system(size: 27))
                        .foregroundColor(.black)
                        .frame(width: 130, height: 82)
                        .multilineTextAlignment(.center)
                        .position(x: 876, y: 354)                    // Amount shown on the computer screen

                    Text("\(amountText(vm.question.correctAnswer)) ريال")
                        .font(.system(size: 27))
                        .foregroundColor(.black)
                        .frame(width: 130, height: 82)
                        .multilineTextAlignment(.center)
                        .position(x: 876, y: 354)

                    // MARK: Money Image

                    Image(vm.question.moneyImageName)
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: vm.question.correctAnswer <= 2 ? 150 : 290,
                            height: vm.question.correctAnswer <= 2 ? 150 : 145
                        )
                        .shadow(radius: 3)
                        .position(x: 512, y: 520)

                    // MARK: Answer Buttons

                    HStack(spacing: 35) {

                        ForEach(
                            vm.displayedAnswers,
                            id: \.self
                        ) { answer in

                            answerButton(answer)
                        }
                    }
                    .position(x: 512, y: 710)

                    // MARK: Next Button

                    if vm.selectedAnswer == vm.question.correctAnswer {

                        Button {
                            vm.nextQuestion()
                        } label: {

                            HStack(spacing: 8) {
                                Text("التالي")
                                Image(systemName: "arrow.left")
                            }
                            .font(
                                .system(
                                    size: 20,
                                    weight: .bold
                                )
                            )
                            .foregroundColor(.white)
                            .padding(.horizontal, 22)
                            .frame(height: 48)
                            .background(purple)
                            .clipShape(Capsule())
                        }
                        .position(x: 900, y: 710)
                    }

                    // MARK: Popups

                    if vm.showRetry {
                        feedbackPopup
                    }

                    if vm.showHelp {
                        helpPopup
                    }

                    if vm.showFinished {
                        finishedPopup
                    }
                }
                .frame(
                    width: canvasWidth,
                    height: canvasHeight
                )
                .scaleEffect(scale)
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
        }
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    // MARK: Product Image

    func productImage(
        _ name: String,
        width: CGFloat,
        height: CGFloat
    ) -> some View {

        Image(name)
            .resizable()
            .scaledToFit()
            .frame(
                width: width,
                height: height
            )
    }

    // MARK: Arabic Numbers

    func amountText(_ amount: Int) -> String {

        switch amount {
        case 1: return "١"
        case 2: return "٢"
        case 5: return "٥"
        case 10: return "١٠"
        case 50: return "٥٠"
        case 100: return "١٠٠"
        default: return "\(amount)"
        }
    }

    // MARK: Answer Button

    func answerButton(_ answer: Int) -> some View {

        let isCorrect =
            vm.selectedAnswer == answer &&
            answer == vm.question.correctAnswer

        return Button {

            vm.checkAnswer(answer)

        } label: {

            ZStack(alignment: .topTrailing) {

                HStack(spacing: 12) {

                    Text(amountText(answer))
                        .font(.system(size: 34))

                    Text("ريال")
                        .font(.system(size: 24))
                }
                .foregroundColor(purple)
                .frame(width: 230, height: 85)
                .background(
                    isCorrect
                    ? Color.green.opacity(0.15)
                    : .white
                )
                .cornerRadius(23)
                .overlay {

                    RoundedRectangle(cornerRadius: 23)
                        .stroke(
                            isCorrect ? Color.green : .clear,
                            lineWidth: 4
                        )
                }
                .shadow(
                    color: purple.opacity(0.2),
                    radius: 2,
                    y: 5
                )

                if isCorrect {

                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.green)
                        .background(.white, in: Circle())
                        .offset(x: 5, y: -10)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(vm.selectedAnswer != nil)
    }

    // MARK: Retry Popup

    var feedbackPopup: some View {

        ZStack {

            Color.black.opacity(0.6)

            VStack(spacing: 16) {

                Image("customerImage")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 90)

                Text("قريب! نجرب مرة ثانية")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(.black)

                Image(vm.question.moneyImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 90)

                Text("شوف الرقم على النقود")
                    .font(.system(size: 20))
                    .foregroundColor(.gray)

                Button {

                    vm.retry()

                } label: {

                    HStack(spacing: 10) {
                        Text("نجرب")
                        Image(systemName: "arrow.clockwise")
                    }
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(width: 250, height: 62)
                    .background(gold)
                    .cornerRadius(20)
                }
            }
            .padding(25)
            .frame(width: 430, height: 400)
            .background(.white)
            .cornerRadius(30)
        }
        .frame(width: 1024, height: 768)
    }

    // MARK: Help Popup

    var helpPopup: some View {

        ZStack {

            Color.black.opacity(0.6)

            VStack(spacing: 20) {

                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 55))
                    .foregroundColor(gold)

                Text("مساعدة")
                    .font(.system(size: 30, weight: .bold))

                Text("انظري إلى قيمة النقود المعروضة، ثم اختاري الإجابة الصحيحة.")
                    .font(.system(size: 22))
                    .multilineTextAlignment(.center)

                Button("إغلاق") {
                    vm.showHelp = false
                }
                .font(.system(size: 22))
                .foregroundColor(.white)
                .padding(.horizontal, 45)
                .padding(.vertical, 12)
                .background(purple)
                .cornerRadius(20)
            }
            .padding(30)
            .frame(width: 470, height: 330)
            .background(.white)
            .cornerRadius(30)
        }
        .frame(width: 1024, height: 768)
    }

    // MARK: Finished Popup

    var finishedPopup: some View {

        ZStack {

            Color.black.opacity(0.6)

            VStack(spacing: 20) {

                Text("🏆")
                    .font(.system(size: 65))

                Text("ممتاز!")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(purple)

                Text("أنهيت جميع المراحل بنجاح")
                    .font(.system(size: 23))
                    .foregroundColor(.black)

                Button {

                    vm.restartGame()

                } label: {

                    Text("العب من جديد")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                        .frame(width: 260, height: 65)
                        .background(gold)
                        .cornerRadius(20)
                }
            }
            .padding(30)
            .frame(width: 460, height: 400)
            .background(.white)
            .cornerRadius(30)
        }
        .frame(width: 1024, height: 768)
    }
}

// MARK: Circle Button

struct CircleButton: View {

    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {

        Button(action: action) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 22,
                        weight: .semibold
                    )
                )
                .foregroundColor(color)
                .frame(width: 50, height: 50)
                .background(.white)
                .clipShape(Circle())
                .shadow(radius: 2)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    RiyalGameView()
}
