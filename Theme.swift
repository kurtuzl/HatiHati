import SwiftUI

extension Color {
    init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        s = s.replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: s).scanHexInt64(&rgb)
        let r = Double((rgb & 0xFF0000) >> 16) / 255
        let g = Double((rgb & 0x00FF00) >> 8) / 255
        let b = Double(rgb & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

enum HHColor {
    static let background = Color(hex: "FAF8F1")
    static let outerBackground = Color(hex: "EFEDE4")
    static let primaryGreen = Color(hex: "146B43")
    static let primaryGreenDark = Color(hex: "0E4E31")
    static let textPrimary = Color(hex: "12231A")
    static let textSecondary = Color(hex: "6E7A72")
    static let textMuted = Color(hex: "8A958D")
    static let textFaint = Color(hex: "A7B0A9")
    static let card = Color.white
    static let pillGreenBg = Color(hex: "DDEDE2")
    static let pillGreenBgLight = Color(hex: "EAF3EC")
    static let inputBg = Color(hex: "F7F8F5")
    static let inputBorder = Color(hex: "EBEDE6")
    static let segmentBg = Color(hex: "EDEBE2")
    static let neutralButtonBg = Color(hex: "F2F5F1")
    static let avatarText = Color(hex: "284534")
    static let error = Color(hex: "C0402F")
    static let errorBg = Color(hex: "FBE7E3")
    static let delete = Color(hex: "D64A3B")
    static let pending = Color(hex: "B08428")
    static let divider = Color(hex: "F0EFE8")
    static let disabledBg = Color(hex: "DDE2DC")
    static let disabledFg = Color(hex: "9FA9A1")
}

enum HHShadow {
    static func card() -> some View { Color.clear }
}

extension View {
    func hhCardShadow() -> some View {
        self.shadow(color: HHColor.textPrimary.opacity(0.05), radius: 10, x: 0, y: 2)
    }

    func hhPrimaryShadow() -> some View {
        self.shadow(color: HHColor.primaryGreen.opacity(0.28), radius: 14, x: 0, y: 8)
    }
}
