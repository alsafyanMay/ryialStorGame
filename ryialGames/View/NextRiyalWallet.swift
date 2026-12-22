import SwiftUI

/// "محفظتي": tap money to pay with it.
struct NextRiyalWallet: View {
    let viewModel: NextRiyalViewModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var notes: [NextRiyalPiece] { viewModel.wallet.filter { !$0.money.isCoin } }
    private var coins: [NextRiyalPiece] { viewModel.wallet.filter { $0.money.isCoin } }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("محفظتي", systemImage: "wallet.pass.fill")
                .font(.title2.bold())

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 24) { row(notes + coins) }
                VStack(spacing: 20) {
                    HStack(spacing: 24) { row(notes) }
                    HStack(spacing: 24) { row(coins) }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .cardStyle()
    }

    private func row(_ pieces: [NextRiyalPiece]) -> some View {
        ForEach(pieces) { piece in
            let isUsed = viewModel.tray.contains(piece)

            Button {
                viewModel.pay(piece)
            } label: {
                moneyImage(piece)
            }
            .buttonStyle(.plain)
            .opacity(isUsed ? 0.12 : 1) // faded, not removed, so nothing moves
            .disabled(isUsed)
            .accessibilityLabel(piece.money.name)
        }
    }

    /// "ساعدني" shakes the coin to tap and puts a gold ring around it.
    /// With Reduce Motion on, only the ring appears.
    private func moneyImage(_ piece: NextRiyalPiece) -> some View {
        let isHinted = piece == viewModel.hintedCoin
        let shakeWidth: CGFloat = isHinted && !reduceMotion ? 8 : 0
        let ringColor = isHinted ? AppColor.reward : .clear

        return MoneyImage(money: piece.money, height: piece.money.isCoin ? 96 : 106)
            .keyframeAnimator(initialValue: 0.0, trigger: viewModel.hintCount) { image, progress in
                image
                    .overlay {
                        Circle()
                            .stroke(ringColor, lineWidth: 6)
                            .opacity(progress > 0 && progress < 1 ? 1 : 0)
                    }
                    .offset(x: shakeWidth * sin(progress * .pi * 6))
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(1.0, duration: 1)
                }
            }
    }
}
