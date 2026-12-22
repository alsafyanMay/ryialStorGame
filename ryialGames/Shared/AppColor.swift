import SwiftUI


enum AppColor {
    // خزامى غامق: ONLY for things that can be pressed, and the current level.
    static let primary = Color(hex: 0x4A2E6F)
    // بنفسجي الجنية: focus and the dashed "put the money here" frame.
    // Never a background for content.
    static let focus = Color(hex: 0x7B549C)
    // ذهبي: reward and gentle "try again". There is no red in the app.
    static let reward = Color(hex: 0xC9A24A)
    static let rewardInk = Color(hex: 0x3B2E10)   // text on gold
    // أخضر الساق: success fills only. On the app background it is 2.85:1, below
    // the 3:1 needed for borders, so text, icons and borders use the ink (6.4:1).
    static let success = Color(hex: 0x7E9A72)
    static let successInk = Color(hex: 0x46603C)
    // خزامى: decoration only (list dots). Never borders or text.
    static let decorative = Color(hex: 0xA98BC9)
    // خزامى فاتح: brand only (app icon). No text on it.
    static let brandLight = Color(hex: 0xD9CCEA)
    // Behind small icons, such as the sound button.
    static let iconBackground = Color(hex: 0xF1ECF7)

    static let background = Color(hex: 0xF6F4F8)
    static let card = Color.white
    static let text = Color(hex: 0x221A2C)
    static let secondaryText = text.opacity(0.64)
    static let separator = text.opacity(0.10)
}

extension Color {
    /// Color(hex: 0x4A2E6F) is the same value as #4A2E6F in the design.
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}
