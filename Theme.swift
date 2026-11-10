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
    static let textBody = Color(hex: "4C5A51")
    static let textSecondary = Color(hex: "6E7A72")
    static let textMuted = Color(hex: "8A958D")
    static let textFaint = Color(hex: "A7B0A9")
    static let iconMuted = Color(hex: "9AA49C")
    static let card = Color.white
    static let pillGreenBg = Color(hex: "DDEDE2")
    static let pillGreenBgLight = Color(hex: "EAF3EC")
    static let mintText = Color(hex: "B9E4C9")
    static let inputBg = Color(hex: "F7F8F5")
    static let inputBorder = Color(hex: "EBEDE6")
    static let segmentBg = Color(hex: "EDEBE2")
    static let authSegmentBg = Color(hex: "F2F3EF")
    static let neutralButtonBg = Color(hex: "F2F5F1")
    static let outlineBorder = Color(hex: "E4E6DF")
    static let checkboxBorder = Color(hex: "CFD4CD")
    static let avatarText = Color(hex: "284534")
    static let error = Color(hex: "C0402F")
    static let errorBg = Color(hex: "FBE7E3")
    static let delete = Color(hex: "D64A3B")
    static let deleteDisabledBg = Color(hex: "ECE6E1")
    static let deleteDisabledFg = Color(hex: "8F8781")
    static let pending = Color(hex: "B08428")
    static let activeChipBg = Color(hex: "FBF0DA")
    static let activeChipFg = Color(hex: "946C16")
    static let strengthWeak = Color(hex: "D7A73C")
    static let strengthTrack = Color(hex: "E9EAE4")
    static let divider = Color(hex: "F0EFE8")
    static let disabledBg = Color(hex: "DDE2DC")
    static let disabledFg = Color(hex: "9FA9A1")
    static let scrim = Color(hex: "0A140E").opacity(0.34)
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

    /// Soft, wide shadow used by the floating white cards on Welcome and Sign In.
    func hhFloatingCardShadow() -> some View {
        self.shadow(color: HHColor.textPrimary.opacity(0.09), radius: 20, x: 0, y: 16)
    }

    /// Fades the view in and slides it up when it first appears, like the
    /// staggered entrance on the Welcome and Sign In screens. Respects
    /// the system Reduce Motion setting.
    func hhAppear(delay: Double = 0, offset: CGFloat = 28) -> some View {
        modifier(HHAppear(delay: delay, offset: offset))
    }
}

struct HHAppear: ViewModifier {
    let delay: Double
    let offset: CGFloat
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : offset)
            .onAppear {
                if reduceMotion {
                    shown = true
                } else {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.86).delay(delay)) {
                        shown = true
                    }
                }
            }
    }
}
