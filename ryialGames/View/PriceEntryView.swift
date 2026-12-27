//
//  PriceEntryView.swift
//  ryialGames
//
//  Created by Massah Abdulaziz Katzah on 17/07/1448 AH.
//

import SwiftUI

struct PriceEntryView: View {
    var viewModel: WalletViewModel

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
                
                    notEnoughActions
                        .padding(.horizontal, isLandscape ? 36 : 28)
                        .padding(.bottom, isLandscape ? 24 : 20)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .toolbar(.hidden, for: .navigationBar)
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
                        viewModel.priceCheckResult = .none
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
                            // تشغيل الصوت لاحقاً
                        }
                        circleIconButton(systemName: "questionmark.circle") {
                            // تفعيل المساعدة لاحقاً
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

    // MARK: - زر هل تكفي؟ / تكفي / لا تكفي
    private var checkButton: some View {
        Button {
            withAnimation(.spring(duration: 0.25)) {
                viewModel.evaluateAffordability()
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: checkIconName)
                    .font(.system(size: 22, weight: .bold))
                Text(checkButtonTitle)
                    .font(.system(size: 26, weight: .semibold))
            }
            .foregroundStyle(checkTextColor)
            .frame(maxWidth: .infinity)
            .frame(height: 82)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(checkShadowColor)
                        .offset(y: 5)
                    RoundedRectangle(cornerRadius: 22)
                        .fill(checkFillColor)
                }
            }
        }
        .buttonStyle(.plain)
        .opacity(viewModel.canCheckPrice ? 1 : 0.65)
        .disabled(!viewModel.canCheckPrice)
    }

    private var checkButtonTitle: String {
        switch viewModel.priceCheckResult {
        case .none: return "هل تكفي؟"
        case .enough: return "تكفي"
        case .notEnough: return "لا تكفي"
        }
    }

    private var checkIconName: String {
        switch viewModel.priceCheckResult {
        case .none: return "checkmark"
        case .enough: return "checkmark"
        case .notEnough: return "xmark"
        }
    }

    private var checkFillColor: Color {
        switch viewModel.priceCheckResult {
        case .none: return .white
        case .enough: return Color(red: 46/255, green: 160/255, blue: 92/255)
        case .notEnough: return Color(red: 214/255, green: 69/255, blue: 69/255)
        }
    }

    private var checkShadowColor: Color {
        switch viewModel.priceCheckResult {
        case .none: return Color(red: 196/255, green: 179/255, blue: 222/255)
        case .enough: return Color(red: 33/255, green: 120/255, blue: 68/255)
        case .notEnough: return Color(red: 164/255, green: 45/255, blue: 45/255)
        }
    }

    private var checkTextColor: Color {
        switch viewModel.priceCheckResult {
        case .none: return Color(red: 61/255, green: 41/255, blue: 89/255)
        case .enough, .notEnough: return .white
        }
    }

    // MARK: - أزرار عند عدم كفاية المبلغ
    private var notEnoughActions: some View {
        let isVisible = viewModel.priceCheckResult == .notEnough

        return HStack(spacing: 24) {
            // الزر الأيمن (الأساسي): نختار شي أرخص
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.priceText = ""
                    viewModel.priceCheckResult = .none
                }
            } label: {
                Text("نختار شي أرخص")
                    .font(.system(size: 23, weight: .medium))
                    .foregroundStyle(Color(red: 61/255, green: 41/255, blue: 89/255))
                    .frame(maxWidth: .infinity)
                    .frame(height: 66)
                    .background {
                        ZStack {
                            Capsule()
                                .fill(Color(red: 196/255, green: 179/255, blue: 222/255))
                                .offset(y: 4)
                            Capsule()
                                .fill(.white)
                        }
                    }
            }
            .buttonStyle(.plain)

            // الزر الأيسر (الثانوي): + أضف فلوس
            Button {
                viewModel.priceCheckResult = .none
                if !viewModel.navigationPath.isEmpty {
                    viewModel.navigationPath.removeLast()
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .semibold))
                    Text("أضف فلوس")
                        .font(.system(size: 23, weight: .medium))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 66)
                .background {
                    Capsule()
                        .strokeBorder(.white, lineWidth: 2)
                }
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: 780)
        .frame(height: 70)
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 14)
        .allowsHitTesting(isVisible)
        .accessibilityHidden(!isVisible)
        .animation(.spring(duration: 0.28), value: isVisible)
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
        // لترتيب الأرقام ١ ٢ ٣ من اليسار لليمين وإبقاء زر المسح باليمين مطابق للتصميم
        .environment(\.layoutDirection, .leftToRight)
    }

    private func digitKey(_ digit: Int, height: CGFloat) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                viewModel.appendDigit(digit)
                viewModel.priceCheckResult = .none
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
                viewModel.priceCheckResult = .none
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

    // صورة مؤقتة للشخصية لين تستقرون على الصورة النهائية
    private var guideAvatar: some View {
        Circle()
            .fill(Color(red: 235/255, green: 227/255, blue: 246/255))
            .overlay {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Color(red: 74/255, green: 46/255, blue: 111/255))
                    .padding(4)
            }
    
    }
}

#Preview("أفقي", traits: .landscapeLeft) {
    PriceEntryView(viewModel: WalletViewModel())
}

#Preview("عمودي", traits: .portrait) {
    PriceEntryView(viewModel: WalletViewModel())
}
