import SwiftUI

/// The product, and the places to put the money: "خذ ٢" + "زد ١".
struct NextRiyalTray: View {
    let viewModel: NextRiyalViewModel

    private var round: NextRiyalRound { viewModel.round }

    var body: some View {
        // A row if it fits, a column if not (portrait or large text).
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20) {
                product
                steps
            }
            VStack(spacing: 20) {
                product
                HStack(spacing: 20) { steps }
            }
            VStack(spacing: 20) {
                product
                steps
            }
        }
        .cardStyle()
    }

    private var product: some View {
        HStack(spacing: 16) {
            AssetImage(name: round.imageName, placeholder: round.name)
                .frame(width: 112, height: 156)
            VStack(spacing: 4) {
                Text(round.name).font(.title.bold())
                Text(viewModel.priceText).font(.largeTitle.bold())
                Text("ريال").font(.title2)
            }
            .fixedSize()
        }
        .tileStyle()
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var steps: some View {
        step(viewModel.takeTitle, slots: 0..<round.riyals)
        Image(systemName: "plus")
            .font(.largeTitle.bold())
            .foregroundStyle(AppColor.secondaryText)
        step(viewModel.addTitle, slots: round.riyals..<round.target)
    }

    private func step(_ title: String, slots: Range<Int>) -> some View {
        let isActive = viewModel.nextSlot.map { slots.contains($0) } ?? false
        let isDone = viewModel.tray.count >= slots.upperBound && viewModel.phase != .tooMuch

        return VStack(spacing: 12) {
            HStack(spacing: 8) {
                Text(title)
                if isDone {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AppColor.successInk)
                }
            }
            .font(.title.bold())
            .fixedSize()

            HStack(spacing: 12) {
                ForEach(slots, id: \.self) { slot($0) }
            }
        }
        .tileStyle()
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(isDone ? AppColor.successInk : AppColor.focus,
                        lineWidth: isDone || isActive ? 4 : 0)
        }
    }

    @ViewBuilder
    private func slot(_ index: Int) -> some View {
        if index < viewModel.tray.count {
            filledSlot(viewModel.tray[index])
        } else {
            emptySlot(isNext: index == viewModel.nextSlot)
        }
    }

    private func filledSlot(_ piece: NextRiyalPiece) -> some View {
        Button {
            viewModel.takeBack(piece)
        } label: {
            MoneyImage(money: piece.money, height: piece.money.isCoin ? 88 : 50)
                .frame(width: 116, height: 116)
                .background(AppColor.card, in: RoundedRectangle(cornerRadius: 20))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(piece == viewModel.extraPiece ? AppColor.reward : AppColor.successInk,
                                      lineWidth: 4)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(piece.money.name)
    }

    /// The faded coin shows what goes here, without words.
    private func emptySlot(isNext: Bool) -> some View {
        Button {
            viewModel.showHint()
        } label: {
            MoneyImage(money: .one, height: 88)
                .grayscale(1)
                .opacity(0.25)
                .frame(width: 116, height: 116)
                .background(AppColor.card, in: RoundedRectangle(cornerRadius: 20))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(isNext ? AppColor.focus : AppColor.text.opacity(0.25),
                                      style: StrokeStyle(lineWidth: isNext ? 4 : 2, dash: [10, 8]))
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("مكان ريال")
    }
}
