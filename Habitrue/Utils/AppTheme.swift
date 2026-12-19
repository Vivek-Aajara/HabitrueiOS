import SwiftUI
import UIKit

extension Color {
    init(hex: String) {
        let s = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: s).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }

    init(light: Color, dark: Color) {
        self.init(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}

enum AppTheme {
    // MARK: - The five palette colours
    static let velvet = Color(hex: "29281E")      // Green Velvet
    static let sandalwood = Color(hex: "857861")  // Golden Sandlewood
    static let almond = Color(hex: "E7D4BB")      // Almond Light
    static let plum = Color(hex: "48252F")        // Plum Wine
    static let carbon = Color(hex: "101211")      // Carbon Powder

    // MARK: - Backgrounds (light = almond paper, dark = velvet to carbon)
    static let background = Color(light: Color(hex: "F6EFE5"), dark: Color(hex: "1C1D17"))
    static let backgroundTop = Color(light: Color(hex: "F9F4EC"), dark: velvet)
    static let backgroundBottom = Color(light: Color(hex: "EFE3D3"), dark: carbon)

    // MARK: - Surfaces
    static let cardDark = Color(light: plum, dark: plum)
    static let cardLight = Color(light: Color(hex: "FFFBF5"), dark: Color(hex: "302F27"))
    static let fieldBackground = Color(light: Color(hex: "EEE3D6"), dark: Color(hex: "3C3A30"))

    // MARK: - Accents
    // accent: Plum Wine in light mode, Warm gold in dark mode
    // accentSecondary: Green Velvet in light mode, Almond Light in dark mode
    static let accent = Color(light: plum, dark: Color(hex: "E2BE91"))
    static let accentSecondary = Color(light: velvet, dark: almond)
    static let warning = sandalwood

    // MARK: - Text
    static let textPrimary = Color(light: velvet, dark: almond)
    static let textSecondary = Color(light: Color(hex: "6B604C"), dark: Color(hex: "A99C84"))
    /// Text on translucent accent glass (buttons, selected chips).
    static let textOnAccent = Color(light: velvet, dark: almond)
    /// Text or icons on a solid accent fill (check marks, level badge, add icon).
    static let onSolid = Color(light: almond, dark: carbon)
    /// Text on the plum / sandalwood streak card (always light).
    static let onStreak = almond

    static let divider = Color(light: velvet.opacity(0.12), dark: almond.opacity(0.12))
    static let scrim = Color(light: carbon.opacity(0.45), dark: carbon.opacity(0.65))

    // MARK: - Status
    static let danger = Color(light: Color(hex: "9B2C3A"), dark: Color(hex: "E58A8A"))
    static let success = Color(light: Color(hex: "4F6B3A"), dark: Color(hex: "A9C48A"))

    // MARK: - Gradients
    static var streakGradient: LinearGradient {
        LinearGradient(colors: [plum, Color(hex: "754047")], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var avatarGradient: LinearGradient {
        LinearGradient(colors: [plum.opacity(0.85), sandalwood.opacity(0.85)], startPoint: .top, endPoint: .bottom)
    }

    // MARK: - Habit colour choices (hex, used by the colour picker)
    static let habitPalette: [String] = ["8E4A5F", "857861", "D4B483", "6F8F72", "B5654A", "5F7F8A"]

    // MARK: - Layout
    static let cornerRadius: CGFloat = 21
    static let spacing: CGFloat = 13
    static let padding: CGFloat = 18

    static var appBackground: some View {
        LinearGradient(
            colors: [backgroundTop, background, backgroundBottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}
