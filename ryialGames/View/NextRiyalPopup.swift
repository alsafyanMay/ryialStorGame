import SwiftUI

/// Appears when the learner pays too much. Shows the money to give back.
struct NextRiyalPopup: View {
    let title: String
    let extraMoney: Money
    let onTryAgain: () -> Void

    var body: some View {
        ZStack {
            AppColor.text.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                AssetImage(name: "lulu_pointing", placeholder: "لولو")
                    .frame(width: 150, height: 138)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.title.bold())
                HStack(spacing: 16) {
                    Text("رجّع هذي")
                        .font(.title2)
                    MoneyImage(money: extraMoney, height: 80)
                        .accessibilityLabel(extraMoney.name)
                }
                TryAgainButton(action: onTryAgain)
            }
            .padding(40)
            .frame(maxWidth: 520)
            .background(AppColor.card, in: RoundedRectangle(cornerRadius: 32))
            .padding()
        }
        .accessibilityAddTraits(.isModal)
    }
}
