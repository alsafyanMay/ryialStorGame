import SwiftUI

struct PinView: View {

    @State private var viewModel = ViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if viewModel.isUnlocked {
            ParentSettingsView()
        } else {
            lockScreen
        }
    }

    private var lockScreen: some View {
        HStack(spacing: 80) {
            keypad
            info
        }
        .environment(\.layoutDirection, .leftToRight)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("BackgroundColor"))
        .overlay(alignment: .topTrailing) {
            backButton
        }
    }

    private var keypad: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(180), spacing: 24), count: 3), spacing: 24) {
            ForEach(viewModel.keys, id: \.self) { key in
                if key.isEmpty {
                    Color.clear
                        .frame(height: 140)
                } else {
                    Button {
                        viewModel.tap(key)
                    } label: {
                        Group {
                            if key == "delete" {
                                Image(systemName: "delete.left")
                                    .foregroundStyle(Color.button)
                            } else {
                                Text(key)
                                    .foregroundStyle(Color.text)
                            }
                        }
                        .font(.system(size: 48))
                        .frame(width: 180, height: 140)
                        .background {
                            RoundedRectangle(cornerRadius: 28)
                                .fill(Color.card)
                                .shadow(color: Color.lilac, radius: 0, y: 6)
                        }
                    }
                }
            }
        }
        .frame(width: 588)
    }

    private var info: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock")
                .font(.system(size: 56))
                .foregroundStyle(Color.button)
                .frame(width: 116, height: 116)
                .background(Color.lightLilac, in: Circle())

            Text("منطقة الأهل")
                .font(.system(size: 44, weight: .bold))
                .foregroundStyle(Color.text)

            Text("الرمز السري هو  \(viewModel.pin)")
                .font(.title2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 36) {
                ForEach(0..<4, id: \.self) { index in
                    let fill: Color = index < viewModel.entered.count ? Color("FocusColor") : Color.card

                    Circle()
                        .fill(fill)
                        .stroke(Color("FocusColor"), lineWidth: 5)
                        .frame(width: 52, height: 52)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)

            Text("الرمز غير صحيح، حاولوا مرة ثانية")
                .font(.title3)
                .foregroundStyle(Color.text)
                .opacity(viewModel.isWrong ? 1 : 0)
        }
        .frame(width: 360)
    }

    private var backButton: some View {
        Button {
            dismiss()
        } label: {
            HStack {
                Text("رجوع")
                Image(systemName: "chevron.right")
            }
            .font(.title3)
            .foregroundStyle(Color.button)
            .padding(.horizontal, 36)
            .frame(height: 68)
            .background {
                Capsule()
                    .fill(Color.card)
                    .shadow(color: Color.lightLilac, radius: 0, y: 5)
            }
        }
        .padding(32)
    }
}

#Preview(traits: .landscapeLeft) {
    PinView()
}
