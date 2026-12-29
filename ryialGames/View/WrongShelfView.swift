//
//  WrongShelfView.swift
//  ryialGames
//
//  صفحة "مو هنا! نجرب مرة ثانية" (٦-٦ راح للرف الغلط)، ونفسها للمنتج والفلوس الغلط
//

import SwiftUI

struct WrongShelfView: View {
    @ObservedObject var viewModel: Level5ViewModel

    var body: some View {
        ZStack {
            L5Card(radius: 40, shadow: L5.light, depth: 8).place(290, 170, 600, 510)
            Circle().fill(Color.white).place(510, 120, 160, 160)
            ZStack {
                Circle().fill(L5.wallLine)
                L5Image("girl_avatar").frame(width: 150, height: 160).offset(y: 14)
            }
            .frame(width: 144, height: 144)
            .clipShape(Circle())
            .place(518, 128, 144, 144)
            L5Text(viewModel.popupTitle, 36).place(290, 292, 600, 54)
            CatalogImage(viewModel.retryImageName).place(430, 365, 320, 146)
            L5Text(viewModel.popupDetail, 23, bold: false, color: L5.ink.opacity(0.72))
                .place(290, 515, 600, 35)
            Button { viewModel.dismissPopup() } label: {
                ZStack {
                    L5Card(radius: 26, fill: L5.gold, shadow: L5.goldShadow, depth: 6)
                    HStack(spacing: 14) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(L5.goldInk)
                        L5Text("نجرب", 28, color: L5.goldInk)
                    }
                }
            }
            .buttonStyle(PressStyle())
            .place(420, 566, 340, 76)
            .accessibilityLabel("نجرب")
        }
    }
}

#Preview("مو هنا", traits: .landscapeLeft) {
    Level5Screen(viewModel: .preview { game in
        guard let item = game.nextItem else { return }
        game.tapShelf(item.shelf == .bread ? .fridge : .bread)
    }, onExit: {})
    .frame(width: L5.size.width, height: L5.size.height)
    .environment(\.layoutDirection, .leftToRight)
}
