//
//  ChipsChoiceView.swift
//  ryialGames
//
//  صفحة "أي شيبس نختار؟" (٦-٤ نختار الشيبس)
//

import SwiftUI

struct ChipsChoiceView: View {
    @ObservedObject var viewModel: Level5ViewModel

    var body: some View {
        ChoiceCard(title: viewModel.popupTitle, detail: viewModel.popupDetail, onClose: { viewModel.dismissPopup() }) {
            option(.large, imageHeight: 214, x: 604)
            option(.small, imageHeight: 140, x: 236)
        }
    }

    private func option(_ choice: BasketGame.ChipsSize, imageHeight: CGFloat, x: CGFloat) -> some View {
        ChoiceOption(name: choice.title, price: choice.price, image: choice.imageName,
                     imageHeight: imageHeight, x: x) { viewModel.choose(choice) }
    }
}

#Preview("أي شيبس نختار؟", traits: .landscapeLeft) {
    Level5Screen(viewModel: .preview { game in
        game.tapShelf(.sweets)
    }, onExit: {})
    .frame(width: L5.size.width, height: L5.size.height)
    .environment(\.layoutDirection, .leftToRight)
}
