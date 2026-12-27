//
//  RiyalGameView.swift
//  ryialGames
//
//  Created by Amal Alqahtani on 14/07/1448 AH.
//
import SwiftUI
import Combine

struct RiyalGameView: View {

    @StateObject private var vm = RiyalGameViewModel()

    let purple = Color(
        red: 74/255,
        green: 46/255,
        blue: 111/255
    )

    let lightPurple = Color(
        red: 227/255,
        green: 216/255,
        blue: 240/255
    )

    let gold = Color(
        red: 202/255,
        green: 160/255,
        blue: 65/255
    )

    var body: some View {

        GeometryReader { geometry in

            let scale = min(
                geometry.size.width / 1024,
                geometry.size.height / 768
            )

            ZStack {

                Color.black

                ZStack {

                    // Background
                    Image("Background")
                        .resizable()
                        .frame(width: 1024, height: 768)

                    // Progress Bar
                    HStack(spacing: 10) {

                        ForEach(0..<5) { index in

                            Capsule()
                                .fill(
                                    index >= 3
                                    ? purple
                                    : lightPurple
                                )
                                .frame(width: 24, height: 9)
                        }

                        Text("اعرف الريال")
                            .font(.system(size: 23))
                            .foregroundColor(.black)
                    }
                    .padding(.horizontal, 25)
                    .frame(height: 58)
                    .background(.white)
                    .clipShape(Capsule())
                    .shadow(
                        color: purple.opacity(0.2),
                        radius: 2,
                        y: 4
                    )
                    .position(x: 512, y: 55)

                    // Help and Sound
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
                            : "speaker.wave.2",
                            color: purple
                        ) {
                            vm.isSoundOn.toggle()
                        }
                    }
                    .position(x: 90, y: 55)

                    // Back Button
                    Button {} label: {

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
                    .position(x: 935, y: 55)

                    // Products Shelves
                    VStack(spacing: 10) {

                        HStack(spacing: 12) {
                            Text("🥤")
                            Text("🥫")
                            Text("🧴")
                            Text("🥤")
                        }
                        .font(.system(size: 42))

                        Rectangle()
                            .fill(purple.opacity(0.8))
                            .frame(height: 12)

                        HStack(spacing: 15) {
                            Text("🍟")
                            Text("🍫")
                            Text("🍪")
                        }
                        .font(.system(size: 40))

                        Rectangle()
                            .fill(purple.opacity(0.8))
                            .frame(height: 12)
                    }
                    .padding(12)
                    .frame(width: 220, height: 200)
                    .background(lightPurple)
                    .cornerRadius(15)
                    .position(x: 155, y: 290)

                    // Seller
                    Text("👨🏻‍💼")
                        .font(.system(size: 165))
                        .position(x: 510, y: 355)

                    // Customer Question
                    HStack(spacing: 15) {

                        Text(vm.question.question)
                            .font(.system(size: 25))
                            .foregroundColor(.black)

                        Text("👩🏻")
                            .font(.system(size: 42))
                            .frame(width: 60, height: 60)
                            .background(lightPurple)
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

                    // Cashier Screen
                    VStack(spacing: 0) {

                        Text("١٠ ريال")
                            .font(.system(size: 29))
                            .foregroundColor(.black)
                            .frame(width: 130, height: 95)
                            .background(.white)
                            .cornerRadius(8)

                        Rectangle()
                            .fill(purple)
                            .frame(width: 38, height: 30)

                        RoundedRectangle(cornerRadius: 8)
                            .fill(purple)
                            .frame(width: 125, height: 25)
                    }
                    .padding(12)
                    .background(purple)
                    .cornerRadius(12)
                    .position(x: 870, y: 405)

                    // Riyal Banknote
                    ZStack {

                        LinearGradient(
                            colors: [
                                Color(
                                    red: 0.88,
                                    green: 0.77,
                                    blue: 0.57
                                ),
                                Color(
                                    red: 0.97,
                                    green: 0.90,
                                    blue: 0.74
                                ),
                                Color(
                                    red: 0.78,
                                    green: 0.65,
                                    blue: 0.45
                                )
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )

                        Text("١٠ ريال")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.brown)
                    }
                    .frame(width: 290, height: 130)
                    .cornerRadius(5)
                    .shadow(radius: 3)
                    .position(x: 510, y: 550)

                    // Answer Buttons
                    HStack(spacing: 35) {

                        ForEach(
                            vm.question.answers,
                            id: \.self
                        ) { answer in

                            answerButton(answer)
                        }
                    }
                    .position(x: 512, y: 710)

                    // Retry Popup
                    if vm.showRetry {
                        feedbackPopup(isCorrect: false)
                    }

                    // Success Popup
                    if vm.showSuccess {
                        feedbackPopup(isCorrect: true)
                    }

                    // Help Popup
                    if vm.showHelp {
                        helpPopup
                    }
                }
                .frame(width: 1024, height: 768)
                .scaleEffect(scale)
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
        }
        .preferredColorScheme(.light)
    }

    // MARK: - Answer Button

    func answerButton(_ answer: Int) -> some View {

        let isSelected = vm.selectedAnswer == answer

        let isCorrect = isSelected &&
        answer == vm.question.correctAnswer

        return Button {

            vm.checkAnswer(answer)

        } label: {

            HStack(spacing: 12) {

                Text(answer == 10 ? "١٠" : "٥")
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
                        isCorrect ? .green : .clear,
                        lineWidth: 5
                    )
            }
            .shadow(
                color: purple.opacity(0.2),
                radius: 2,
                y: 5
            )
        }
        .buttonStyle(.plain)
        .disabled(vm.selectedAnswer != nil)
    }

    // MARK: - Feedback Popup

    func feedbackPopup(isCorrect: Bool) -> some View {

        ZStack {

            Color.black.opacity(0.6)

            VStack(spacing: 18) {

                Text("👩🏻")
                    .font(.system(size: 85))

                Text(
                    isCorrect
                    ? "أحسنت! إجابة صحيحة"
                    : "قريب! نجرب مرة ثانية"
                )
                .font(.system(size: 29, weight: .semibold))
                .foregroundColor(.black)

                Text("١٠ ريال")
                    .font(.system(size: 35))
                    .foregroundColor(.brown)
                    .frame(width: 270, height: 105)
                    .background(lightPurple)
                    .cornerRadius(8)

                Text("شوف الرقم اللي على الورقة")
                    .font(.system(size: 20))
                    .foregroundColor(.gray)

                Button {

                    if isCorrect {
                        vm.nextQuestion()
                    } else {
                        vm.retry()
                    }

                } label: {

                    HStack {

                        Text(isCorrect ? "التالي" : "نجرب")

                        Image(
                            systemName: isCorrect
                            ? "arrow.left"
                            : "arrow.clockwise"
                        )
                    }
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(width: 300, height: 70)
                    .background(gold)
                    .cornerRadius(22)
                }
            }
            .padding(25)
            .frame(width: 510, height: 475)
            .background(.white)
            .cornerRadius(35)
        }
    }

    // MARK: - Help Popup

    var helpPopup: some View {

        ZStack {

            Color.black.opacity(0.6)

            VStack(spacing: 20) {

                Text("💡")
                    .font(.system(size: 55))

                Text("مساعدة")
                    .font(.system(size: 30, weight: .bold))

                Text("انظري إلى الرقم المكتوب على الورقة النقدية.")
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
    }
}

// MARK: - Circle Button

struct CircleButton: View {

    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {

        Button(action: action) {

            Image(systemName: icon)
                .font(.system(size: 22, weight: .semibold))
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
