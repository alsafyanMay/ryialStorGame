
import SwiftUI

struct PayMoreView: View {
    @StateObject private var vm = PayMoreViewModel()

    private let purple = Color(red: 74/255, green: 46/255, blue: 111/255)
    private let lightPurple = Color(red: 227/255, green: 216/255, blue: 240/255)
    private let wavePurple = Color(red: 137/255, green: 94/255, blue: 165/255)
    private let gold = Color(red: 202/255, green: 160/255, blue: 65/255)
    private let green = Color(red: 91/255, green: 126/255, blue: 78/255)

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
                    lightPurple

                    // Background Waves
                    PayMoreWaveShape(startY: 25, endY: 10)
                        .fill(wavePurple)
                        .frame(width: canvasWidth, height: 270)
                        .position(x: 512, y: 670)

                    PayMoreWaveShape(startY: 45, endY: 25)
                        .fill(purple)
                        .frame(width: canvasWidth, height: 270)
                        .position(x: 512, y: 670)

                    // Progress Bar
                    HStack(spacing: 10) {
                        ForEach(0..<vm.questions.count, id: \.self) { index in
                            Capsule()
                                .fill(
                                    index <= vm.currentQuestion
                                    ? purple
                                    : Color(red: 220/255, green: 205/255, blue: 235/255)
                                )
                                .frame(width: 22, height: 8)
                        }

                        Text("أغلى أو أرخص؟")
                            .font(.system(size: 23))
                            .foregroundColor(.black)
                    }
                    .padding(.horizontal, 35)
                    .frame(height: 55)
                    .background(.white)
                    .clipShape(Capsule())
                    .shadow(color: purple.opacity(0.2), radius: 2, y: 4)
                    .position(x: 512, y: 55)

                    // Question Number
                    Text("\(arabicNumber(vm.currentQuestion + 1))-٥")
                        .font(.system(size: 23, weight: .bold))
                        .foregroundColor(.gray)
                        .position(x: 90, y: 20)

                    // Sound Button
                    Button {} label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundColor(purple)
                            .frame(width: 48, height: 48)
                            .background(.white)
                            .clipShape(Circle())
                            .shadow(color: purple.opacity(0.2), radius: 2, y: 3)
                    }
                    .buttonStyle(.plain)
                    .position(x: 65, y: 60)

                    // Back Button
                    Button {} label: {
                        HStack(spacing: 12) {
                            Text("رجوع")
                            Image(systemName: "chevron.right")
                        }
                        .font(.system(size: 20))
                        .foregroundColor(purple)
                        .frame(width: 120, height: 48)
                        .background(.white)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .position(x: 920, y: 60)

                    // Customer Question
                    HStack(spacing: 0) {
                        Spacer()

                        Text("وش الأرخص؟")
                            .offset(x: 40)
                            .font(.system(size: 25))
                            .foregroundColor(purple)

                        Spacer()

                        Image("customerImage")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 55, height: 55)
                            .padding(.trailing, 15)
                    }
                    .frame(width: 330, height: 75)
                    .background(.white)
                    .clipShape(Capsule())
                    .shadow(color: purple.opacity(0.2), radius: 3, y: 4)
                    .position(x: 760, y: 150)
                    
                    
                    // Product Cards
                    HStack(spacing: 35) {
                        ForEach(vm.products) { product in
                            productCard(product)
                        }
                    }
                    .position(x: 512, y: 413)

                    // Correct Answer Message
                    if vm.showCorrect {
                        HStack(spacing: 10) {
                            Text("صح! \(vm.question.products.first(where: { $0.id == vm.question.correctAnswer })?.name ?? "") أرخص")

                            Image(systemName: "checkmark")
                        }
                        .font(.system(size: 21, weight: .medium))
                        .foregroundColor(green)
                        .padding(.horizontal, 22)
                        .frame(height: 50)
                        .background(Color(red: 235/255, green: 242/255, blue: 231/255))
                        .clipShape(Capsule())
                        .overlay(
                            Capsule().stroke(green, lineWidth: 2)
                        )
                        .position(x: 190, y: 165)

                        // Next Button
                        Button {
                            vm.nextQuestion()
                        } label: {
                            HStack(spacing: 15) {
                                Text("التالي")
                                Image(systemName: "chevron.left")
                            }
                            .font(.system(size: 23, weight: .bold))
                            .foregroundColor(purple)
                            .frame(width: 330, height: 68)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 22))
                            .shadow(color: purple.opacity(0.25), radius: 2, y: 5)
                        }
                        .buttonStyle(.plain)
                        .position(x: 512, y: 690)

                    } else {
                        Text("اضغط على الأرخص")
                            .font(.system(size: 25, weight: .medium))
                            .foregroundColor(.white)
                            .position(x: 512, y: 680)
                    }

                    // Wrong Answer Popup
                    if vm.showWrong {
                        ZStack {
                            Color.black.opacity(0.58)

                            VStack(spacing: 12) {
                                Image("customerImage")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 100, height: 100)
                                    .background(lightPurple)
                                    .clipShape(Circle())
                                    .padding(.top, -48)

                                Text("قريب! نجرب مرة ثانية")
                                    .font(.system(size: 27, weight: .bold))
                                    .foregroundColor(.black)

                                // Products with one "أو"
                                HStack(spacing: 15) {
                                    ForEach(Array(vm.products.enumerated()), id: \.element.id) { index, product in
                                        VStack(spacing: 5) {
                                            Image(product.imageName)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 65, height: 70)

                                            Text(arabicNumber(product.price))
                                                .font(.system(size: 26, weight: .bold))
                                                .foregroundColor(.black)
                                        }

                                        if index == 0 {
                                            Text("أو")
                                                .font(.system(size: 18))
                                                .foregroundColor(.black)
                                        }
                                    }
                                }

                                Text("الأرخص هو اللي ريالاته أقل")
                                    .font(.system(size: 18))
                                    .foregroundColor(.gray)

                                // Retry Button
                                Button {
                                    vm.retry()
                                } label: {
                                    HStack(spacing: 12) {
                                        Text("نجرب")
                                        Image(systemName: "arrow.clockwise")
                                    }
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundColor(.black)
                                    .frame(width: 220, height: 55)
                                    .background(gold)
                                    .cornerRadius(20)
                                }
                                .buttonStyle(.plain)
                                .padding(.bottom, 5)
                            }
                            .padding(.horizontal, 25)
                            .padding(.bottom, 15)
                            .frame(width: 480, height: 400)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 30))
                            .shadow(color: purple.opacity(0.25), radius: 5, y: 5)
                        }
                        .frame(width: canvasWidth, height: canvasHeight)
                    }

                    // Finished Popup
                    if vm.showFinished {
                        ZStack {
                            Color.black.opacity(0.6)

                            VStack(spacing: 20) {
                                Text("🏆")
                                    .font(.system(size: 65))

                                Text("ممتاز!")
                                    .font(.system(size: 34, weight: .bold))
                                    .foregroundColor(purple)

                                Text("أنهيتِ جميع المراحل بنجاح")
                                    .font(.system(size: 23))
                                    .foregroundColor(.black)

                                Button {
                                    vm.restartGame()
                                } label: {
                                    Text("العب من جديد")
                                        .font(.system(size: 23, weight: .bold))
                                        .foregroundColor(.black)
                                        .frame(width: 250, height: 60)
                                        .background(gold)
                                        .cornerRadius(20)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(30)
                            .frame(width: 460, height: 400)
                            .background(.white)
                            .cornerRadius(30)
                        }
                        .frame(width: canvasWidth, height: canvasHeight)
                    }
                }
                .frame(width: canvasWidth, height: canvasHeight)
                .scaleEffect(scale)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    // Product Card
    private func productCard(_ product: CompareProduct) -> some View {
        let isSelected = vm.selectedProduct == product.id
        let isCorrect = product.id == vm.question.correctAnswer

        return Button {
            vm.selectProduct(product.id)
        } label: {
            VStack(spacing: 8) {
                Image(product.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 145, height: 145)

                Text(product.name)
                    .font(.system(size: 23))
                    .foregroundColor(.black)

                HStack(spacing: 8) {
                    Text(arabicNumber(product.price))
                        .font(.system(size: 34, weight: .bold))

                    Text("ريال")
                        .font(.system(size: 22))
                }
                .foregroundColor(.black)

                HStack(spacing: 7) {
                    ForEach(0..<product.price, id: \.self) { _ in
                        Image("coin1Image")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 43, height: 43)
                    }
                }
            }
            .frame(width: 296, height: 328)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 25))
            .overlay {
                RoundedRectangle(cornerRadius: 25)
                    .stroke(
                        vm.showCorrect && isCorrect
                        ? green
                        : (isSelected && !isCorrect ? Color.red : Color.clear),
                        lineWidth: 4
                    )
            }
            .overlay(alignment: .topTrailing) {
                if vm.showCorrect && isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 42))
                        .foregroundColor(green)
                        .background(.white, in: Circle())
                        .offset(x: 12, y: -12)
                }
            }
            .shadow(color: purple.opacity(0.15), radius: 2, y: 4)
        }
        .buttonStyle(.plain)
        .disabled(vm.selectedProduct != nil)
    }

    // Arabic Numbers
    private func arabicNumber(_ number: Int) -> String {
        switch number {
        case 1: return "١"
        case 2: return "٢"
        case 3: return "٣"
        case 4: return "٤"
        case 5: return "٥"
        default: return "\(number)"
        }
    }
}

// Wave Shape
struct PayMoreWaveShape: Shape {
    var startY: CGFloat
    var endY: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()

        path.move(to: CGPoint(x: 0, y: startY))

        path.addCurve(
            to: CGPoint(x: rect.width, y: endY),
            control1: CGPoint(x: rect.width * 0.28, y: startY - 35),
            control2: CGPoint(x: rect.width * 0.72, y: endY + 45)
        )

        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()

        return path
    }
}

#Preview {
    PayMoreView()
}
