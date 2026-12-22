import SwiftUI
import UIKit

// SHARED: images and cards.

/// Shows an image from Assets, or a labelled box while it is missing.
struct AssetImage: View {
    let name: String
    let placeholder: String

    var body: some View {
        if UIImage(named: name) != nil {
            Image(name)
                .resizable()
                .scaledToFit()
        } else {
            RoundedRectangle(cornerRadius: 12)
                .fill(AppColor.iconBackground)
                .overlay { Text(placeholder).font(.headline) }
        }
    }
}

struct MoneyImage: View {
    let money: Money
    let height: CGFloat

    var body: some View {
        AssetImage(name: money.imageName, placeholder: ArabicNumber.text(money.rawValue))
            .frame(width: money.isCoin ? height : height * 2, height: height)
    }
}

/// The white card behind each section.
struct CardStyle: ViewModifier {
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(AppColor.card, in: RoundedRectangle(cornerRadius: 16))
            .overlay {
                // Darker border when Increase Contrast is on.
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(contrast == .increased ? AppColor.secondaryText : AppColor.separator)
            }
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }

    /// The light box inside a card.
    func tileStyle() -> some View {
        padding(12)
            .background(AppColor.background, in: RoundedRectangle(cornerRadius: 24))
    }
}
