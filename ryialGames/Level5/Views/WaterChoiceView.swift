//
//  WaterChoiceView.swift
//  ryialGames
//
//  صفحة "وين المويه؟" (٦-٨ نختار المويه من الثلاجة)
//

import SwiftUI

struct WaterChoiceView: View {
    @ObservedObject var viewModel: Level5ViewModel

    var body: some View {
        ChoiceCard(title: viewModel.popupTitle, detail: viewModel.popupDetail, onClose: { viewModel.dismissPopup() }) {
            option(.water, imageHeight: 214, x: 604)
            option(.shani, imageHeight: 190, x: 236)
        }
    }

    private func option(_ choice: BasketGame.Drink, imageHeight: CGFloat, x: CGFloat) -> some View {
        ChoiceOption(name: choice.title, price: choice.price, image: choice.imageName,
                     imageHeight: imageHeight, x: x) { viewModel.choose(choice) }
    }
}

#Preview("وين المويه؟", traits: .landscapeLeft) {
    Level5Screen(viewModel: .preview { game in
        game.tapShelf(.sweets)
        game.choose(.large)
        game.tapShelf(.fridge)
    }, onExit: {})
    .frame(width: L5.size.width, height: L5.size.height)
    .environment(\.layoutDirection, .leftToRight)
}
