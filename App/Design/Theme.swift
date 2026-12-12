import SwiftUI
import UIKit

/// The app's look: warm paper, dark ink, one accent. Serif for Scripture and titles,
/// monospaced for counts and labels. Every screen takes its colours and type from here.
enum Theme {
    static let paper = dynamic(light: 0xF6F1E7, dark: 0x15130F)
    static let ink = dynamic(light: 0x1F1B16, dark: 0xECE6DA)
    static let muted = dynamic(light: 0x7A7266, dark: 0x9A9184)
    static let rule = dynamic(light: 0xD9D0BF, dark: 0x2E2A23)
    static let accent = dynamic(light: 0x7A2E24, dark: 0xD08A6E)

    static let margin: CGFloat = 24
    static let hairline: CGFloat = 1

    static func serif(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .serif).weight(weight)
    }

    static func label(_ style: Font.TextStyle = .caption) -> Font {
        .system(style, design: .monospaced)
    }

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

/// A full-width hairline in the theme's rule colour.
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Theme.rule).frame(height: Theme.hairline)
    }
}
