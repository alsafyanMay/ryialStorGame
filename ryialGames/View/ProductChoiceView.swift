//
//  ProductChoiceView.swift
//  ryialGames
//
//  نافذة اختيار المنتج من الرف: المنتج اللي في القائمة وواحد ثاني معه
//

import SwiftUI

struct ProductChoiceView: View {
    @ObservedObject var viewModel: Level5ViewModel
    let options: [BasketGame.Item]

    var body: some View {
        ChoiceCard(title: viewModel.popupTitle, detail: viewModel.popupDetail, onClose: { viewModel.dismissPopup() }) {
            ForEach(Array(options.enumerated()), id: \.offset) { index, item in
                ChoiceOption(name: item.name, price: item.price, image: item.image, imageHeight: 206,
                             x: options.count == 1 ? 420 : (index == 0 ? 604 : 236)) { viewModel.choose(item) }
            }
        }
    }
}

#Preview("نختار المنتج", traits: .landscapeLeft) {
    Level5Screen(viewModel: .preview { game in
        if let item = game.nextItem { game.tapShelf(item.shelf) }
    }, onExit: {})
    .frame(width: L5.size.width, height: L5.size.height)
    .environment(\.layoutDirection, .leftToRight)
}
