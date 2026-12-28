//
//  PriceEntryView.swift
//  ryialGames
//
//  Created by Massah Abdulaziz Katzah on 17/07/1448 AH.
//

import SwiftData
import SwiftUI

struct PriceEntryView: View {
    var viewModel: WalletViewModel
    @Environment(\.modelContext) private var context
    /// كم مرة انضغط زر المساعدة.
    @State private var helpPresses = 0

    var body: some View {
        ZStack {
            priceBackground

            GeometryReader { geo in
                let isLandscape = geo.size.width > geo.size.height

                VStack(spacing: isLandscape ? 20 : 18) {
                    topBar
                        .padding(.horizontal, 28)
                        .padding(.top, 16)
                    
                    if isLandscape {
                        landscapeContent(geo: geo)
                            .padding(.horizontal, 36)
                    } else {
                        portraitContent(geo: geo)
                            .padding(.horizontal, 28)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }

            if viewModel.showNotEnough {
                NotEnoughPopup(viewModel: viewModel)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { speak("wallet-how-much") }
        .onChange(of: viewModel.showNotEnough) { _, isShown in
            if isShown { speak("wallet-you-cant-buy") }
        }
    }

    private func speak(_ key: String) {
        VoicePlayer.shared.play(key: key, context: context)
    }

    // MARK: - توزيع أفقي (يمين: السعر والزر | يسار: الأرقام)
    private func landscapeContent(geo: GeometryProxy) -> some View {
        let boxHeight = min(max(geo.size.height * 0.30, 180), 250)
        let keyHeight = min(max(geo.size.height * 0.11, 66), 88)

        return HStack(alignment: .bottom, spacing: 44) {
            VStack(spacing: 18) {
                promptBubble
                priceDisplayBox(height: boxHeight)
                balanceBanner
                checkButton
            }
            .frame(maxWidth: .infinity)

            keypad(keyHeight: keyHeight)
                .frame(maxWidth: geo.size.width * 0.43)
        }
        .frame(maxHeight: .infinity, alignment: .center)
    }

    // MARK: - توزيع عمودي
    private func portraitContent(geo: GeometryProxy) -> some View {
        let boxHeight = min(max(geo.size.height * 0.16, 150), 200)
        let keyHeight = min(max(geo.size.height * 0.072, 68), 86)

        return VStack(spacing: 18) {
            promptBubble
            priceDisplayBox(height: boxHeight)
            balanceBanner
            checkButton

            Spacer(minLength: 10)

            keypad(keyHeight: keyHeight)
                .frame(maxWidth: 520)
        }
        .frame(maxHeight: .infinity)
    }

    // MARK: - الخلفية المتدرجة بالموجات
    private var priceBackground: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Color(red: 243/255, green: 238/255, blue: 249/255)

                // موجة فاتحة في الجزء العلوي
                Path { path in
                    path.move(to: CGPoint(x: 0, y: h * 0.16))
                    path.addQuadCurve(
                        to: CGPoint(x: w, y: h * 0.12),
                        control: CGPoint(x: w * 0.45, y: h * 0.24)
                    )
                    path.addLine(to: CGPoint(x: w, y: h))
                    path.addLine(to: CGPoint(x: 0, y: h))
                    path.closeSubpath()
                }
                .fill(Color(red: 229/255, green: 218/255, blue: 242/255))

                // حافة الموجة البنفسجية
                Path { path in
                    path.move(to: CGPoint(x: 0, y: h * 0.62))
                    path.addCurve(
                        to: CGPoint(x: w, y: h * 0.59),
                        control1: CGPoint(x: w * 0.35, y: h * 0.68),
                        control2: CGPoint(x: w * 0.72, y: h * 0.52)
                    )
                    path.addLine(to: CGPoint(x: w, y: h))
                    path.addLine(to: CGPoint(x: 0, y: h))
                    path.closeSubpath()
                }
                .fill(Color(red: 118/255, green: 86/255, blue: 158/255))

                // المنطقة البنفسجية الغامقة بالأسفل
                Path { path in
                    path.move(to: CGPoint(x: 0, y: h * 0.65))
                    path.addCurve(
                        to: CGPoint(x: w, y: h * 0.62),
                        control1: CGPoint(x: w * 0.35, y: h * 0.71),
                        control2: CGPoint(x: w * 0.72, y: h * 0.55)
                    )
                    path.addLine(to: CGPoint(x: w, y: h))
                    path.addLine(to: CGPoint(x: 0, y: h))
                    path.closeSubpath()
                }
                .fill(Color(red: 74/255, green: 46/255, blue: 111/255))
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - الشريط العلوي
    private var topBar: some View {
            ZStack {
                Text("محفظتي")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
                    .frame(minWidth: 260, maxWidth: 380)
                    .frame(height: 52)
                    .background {
                        ZStack {
                            Capsule()
                                .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                                .offset(y: 3)
                            Capsule()
                                .fill(.white)
                        }
                    }

                HStack {
                    Button {
                        if !viewModel.navigationPath.isEmpty {
                            viewModel.navigationPath.removeLast()
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 17, weight: .semibold))
                                .environment(\.layoutDirection, .leftToRight)
                            Text("رجوع")
                                .font(.system(size: 19, weight: .medium))
                        }
                        .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
                        .padding(.horizontal, 24)
                        .frame(height: 50)
                        .background {
                            ZStack {
                                Capsule()
                                    .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                                    .offset(y: 3)
                                Capsule()
                                    .fill(.white)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    HStack(spacing: 12) {
                        circleIconButton(systemName: "speaker.wave.2") {
                            speak("wallet-how-much")
                        }
                        circleIconButton(systemName: "questionmark.circle") {
                            helpPresses += 1
                        }
                    }
                }
            }
        }

    private func circleIconButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
                .frame(width: 50, height: 50)
                .background {
                    ZStack {
                        Circle()
                            .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                            .offset(y: 3)
                        Circle()
                            .fill(.white)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    // MARK: - فقاعة الشخصية
    private var promptBubble: some View {
        HStack(spacing: 14) {
            guideAvatar
                .frame(width: 56, height: 56)

            Text(viewModel.pricePromptText)
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))

            Spacer(minLength: 8)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                Capsule()
                    .fill(Color(red: 202/255, green: 188/255, blue: 224/255))
                    .offset(y: 3)
                Capsule()
                    .fill(.white)
            }
        }
    }

    // MARK: - مربع عرض السعر
    private func priceDisplayBox(height: CGFloat) -> some View {
        let isEmpty = viewModel.priceDisplayText.isEmpty
        let displayedText = isEmpty ? "٠" : viewModel.priceDisplayText

        return HStack(alignment: .firstTextBaseline, spacing: 18) {
            Text(displayedText)
                .font(.system(size: 96, weight: .medium))
                .foregroundStyle(
                    Color(red: 34/255, green: 26/255, blue: 44/255)
                        .opacity(isEmpty ? 0.25 : 1)
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            Text("ريال")
                .font(.system(size: 32, weight: .regular))
                .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
        }
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .background(.white, in: RoundedRectangle(cornerRadius: 26))
        .overlay {
            RoundedRectangle(cornerRadius: 26)
                .strokeBorder(Color(red: 118/255, green: 86/255, blue: 158/255), lineWidth: 5)
        }
    }

    // MARK: - شريط رصيد المحفظة
    private var balanceBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "wallet.bifold") // بدّليه بـ "wallet.pass" لو طلع خطأ إصدار
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(Color(red: 74/255, green: 46/255, blue: 111/255))

            Text("معنا \(viewModel.toArabicDigits(viewModel.totalBalance)) ريال")
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 74)
        .background(
            Color(red: 218/255, green: 206/255, blue: 234/255),
            in: RoundedRectangle(cornerRadius: 22)
        )
    }

    // MARK: - زر هل تكفي؟ (يفتح صفحة النتيجة)
    private var checkButton: some View {
        Button {
            viewModel.showResult()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "checkmark")
                    .font(.system(size: 22, weight: .bold))
                Text("هل تكفي؟")
                    .font(.system(size: 26, weight: .semibold))
            }
            .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
            .frame(maxWidth: .infinity)
            .frame(height: 82)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(Color(red: 196/255, green: 179/255, blue: 222/255))
                        .offset(y: 5)
                    RoundedRectangle(cornerRadius: 22)
                        .fill(.white)
                }
            }
        }
        .buttonStyle(.plain)
        .helpHint(helpPresses, isTarget: viewModel.canCheckPrice, radius: 22)
        .opacity(viewModel.canCheckPrice ? 1 : 0.65)
        .disabled(!viewModel.canCheckPrice)
    }

    // MARK: - لوحة الأرقام
    private func keypad(keyHeight: CGFloat) -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                digitKey(1, height: keyHeight)
                digitKey(2, height: keyHeight)
                digitKey(3, height: keyHeight)
            }
            HStack(spacing: 16) {
                digitKey(4, height: keyHeight)
                digitKey(5, height: keyHeight)
                digitKey(6, height: keyHeight)
            }
            HStack(spacing: 16) {
                digitKey(7, height: keyHeight)
                digitKey(8, height: keyHeight)
                digitKey(9, height: keyHeight)
            }
            HStack(spacing: 16) {
                Color.clear
                    .frame(maxWidth: .infinity)
                    .frame(height: keyHeight)
                digitKey(0, height: keyHeight)
                deleteKey(height: keyHeight)
            }
        }
        // قبل ما يكتب السعر: الأرقام كلها تهتز
        .padding(10)
        .helpHint(helpPresses, isTarget: !viewModel.canCheckPrice, radius: 28)
        .padding(-10)
        // لترتيب الأرقام ١ ٢ ٣ من اليسار لليمين وإبقاء زر المسح باليمين مطابق للتصميم
        .environment(\.layoutDirection, .leftToRight)
    }

    private func digitKey(_ digit: Int, height: CGFloat) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                viewModel.appendDigit(digit)
            }
        } label: {
            Text(viewModel.toArabicDigits(digit))
                .font(.system(size: 36, weight: .medium))
                .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(red: 196/255, green: 179/255, blue: 222/255))
                            .offset(y: 4)
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    private func deleteKey(height: CGFloat) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                if !viewModel.priceText.isEmpty {
                    viewModel.priceText.removeLast()
                }
            }
        } label: {
            Image(systemName: "delete.left")
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(red: 196/255, green: 179/255, blue: 222/255))
                            .offset(y: 4)
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    private var guideAvatar: some View { LuluFace() }
}

#Preview("أفقي", traits: .landscapeLeft) {
    PriceEntryView(viewModel: WalletViewModel())
}

#Preview("عمودي", traits: .portrait) {
    PriceEntryView(viewModel: WalletViewModel())
}
