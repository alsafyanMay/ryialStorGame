import SwiftUI

// SHARED by all games. The team's buttons, so they look the same everywhere.
// The design (font, size, color, corner) is the code the team agreed on.
//
// How to use them in any game:
//     NextButton { viewModel.nextRound() }
//         .disabled(!viewModel.isCorrect)
//     BackButton { onBack() }

/// زر التالي
struct NextButton: View {
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text("التالي")
                Image(systemName: "arrow.left")
            }
            .font(.title3.bold())
            // WHY gray when disabled: purple means "you can press this".
            .foregroundStyle(isEnabled ? .white : AppColor.secondaryText)
            .frame(minWidth: 160, minHeight: 56)
            .background(isEnabled ? AppColor.primary : AppColor.separator,
                        in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

/// زر الرجوع
struct BackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            CapsuleLabel(title: "رجوع", systemImage: "arrow.right")
        }
        .buttonStyle(.plain)
    }
}

/// زر المساعدة: the same shape as BackButton.
struct HelpButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            CapsuleLabel(title: "ساعدني", systemImage: "questionmark.circle")
        }
        .buttonStyle(.plain)
    }
}

/// زر جرّب مرة ثانية: the same size as NextButton, in calm gold.
struct TryAgainButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: "arrow.counterclockwise")
                Text("جرّب مرة ثانية")
            }
            .font(.title3.bold())
            .foregroundStyle(AppColor.rewardInk)
            .padding(.horizontal, 24)
            .frame(minWidth: 160, minHeight: 56)
            .background(AppColor.reward, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

private struct CapsuleLabel: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
            Text(title)
        }
        .font(.title3.bold())
        .foregroundStyle(AppColor.primary)
        .padding(.horizontal, 16)
        .frame(minHeight: 48)
        .background(AppColor.iconBackground, in: Capsule())
    }
}

#Preview("الأزرار") {
    VStack(spacing: 24) {
        BackButton {}
        HelpButton {}
        NextButton {}
        NextButton {}.disabled(true)
        TryAgainButton {}
    }
    .environment(\.layoutDirection, .rightToLeft)
}
