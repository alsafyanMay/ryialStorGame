import SwiftUI

// VIEW: the whole screen. Each part is in its own small file.

struct NextRiyalView: View {
    var onBack: () -> Void = {}
    var onFinish: () -> Void = {}

    @State private var viewModel = NextRiyalViewModel()

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: 20) {
                        instruction
                        NextRiyalTray(viewModel: viewModel)
                        NextRiyalWallet(viewModel: viewModel)
                    }
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                }
                .scrollBounceBehavior(.basedOnSize)
                footer
            }
            .accessibilityHidden(viewModel.phase == .tooMuch)

            if let extraPiece = viewModel.extraPiece {
                NextRiyalPopup(title: viewModel.instruction, extraMoney: extraPiece.money) {
                    viewModel.tryAgain()
                }
            }
        }
        .foregroundStyle(AppColor.text)
        .background(AppColor.background)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.colorScheme, .light)
    }

    private var header: some View {
        ZStack {
            VStack(spacing: 8) {
                Text("ادفع بريال زيادة")
                    .font(.headline)
                HStack(spacing: 6) {
                    ForEach(viewModel.rounds.indices, id: \.self) { index in
                        Capsule()
                            .fill(index <= viewModel.roundIndex ? AppColor.primary : AppColor.separator)
                            .frame(width: 32, height: 8)
                    }
                }
            }
            HStack {
                BackButton(action: onBack)
                Spacer()
                HelpButton { viewModel.showHint() }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 8)
        .background(AppColor.card)
    }

    private var instruction: some View {
        HStack(spacing: 16) {
            if viewModel.isCorrect {
                Image(systemName: "checkmark.circle.fill")
            }
            Text(viewModel.instruction)
            Spacer()
        }
        .font(.largeTitle.bold())
        .foregroundStyle(viewModel.isCorrect ? AppColor.successInk : AppColor.text)
    }

    private var footer: some View {
        HStack(spacing: 14) {
            if viewModel.isCorrect {
                Text("الباقي لك")
                AssetImage(name: "halala_50", placeholder: "٥٠")
                    .frame(width: 64, height: 64)
                    .accessibilityHidden(true)
                Text(viewModel.changeText)
            }
            Spacer()
            NextButton { goNext() }
                .disabled(!viewModel.isCorrect)
        }
        .font(.title2.bold())
        .frame(minHeight: 68) // same height always, so the screen does not jump
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(AppColor.card)
    }

    private func goNext() {
        if viewModel.isLastRound {
            onFinish()
        } else {
            viewModel.nextRound()
        }
    }
}

#Preview("أفقي", traits: .landscapeLeft) {
    NextRiyalView()
}

#Preview("عمودي") {
    NextRiyalView()
}
