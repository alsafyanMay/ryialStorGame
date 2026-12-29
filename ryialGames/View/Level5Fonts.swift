import CoreText
import Foundation

/// يسجّل خط IBM Plex Sans Arabic من ملفات التطبيق، فما نحتاج نعدّل Info.plist.
enum Level5Fonts {
    static let registerOnce: Void = {
        for name in ["IBMPlexSansArabic-Bold", "IBMPlexSansArabic-Regular"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }()
}
