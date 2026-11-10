import SwiftUI

/// First screen for signed-out users: a sample bill card, the
/// "Split the bill. Not the friendship." headline, and two buttons.
struct WelcomeView: View {
    var onCreateAccount: () -> Void
    var onLogIn: () -> Void

    private let sample: [(initial: String, color: Color)] = [
        ("K", Color(hex: "DCE9DA")),
        ("L", Color(hex: "D9E4F1")),
        ("T", Color(hex: "F4DEE3")),
        ("G", Color(hex: "F3E7C9"))
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BrandMark()
                .hhAppear(delay: 0)

            Spacer(minLength: 20)

            billCard
                .hhAppear(delay: 0.08)

            Spacer(minLength: 20)

            (Text("Split the bill.\n")
                .foregroundColor(HHColor.textPrimary)
             + Text("Not the friendship.")
                .foregroundColor(HHColor.primaryGreen))
                .font(.system(size: 34, weight: .bold))
                .tracking(-1)
                .lineSpacing(0)
                .hhAppear(delay: 0.2)

            Text("Equal or custom shares, payment tracking, and a clear history for every barkada expense.")
                .font(.system(size: 15.5))
                .foregroundColor(HHColor.textSecondary)
                .lineSpacing(4)
                .padding(.top, 12)
                .hhAppear(delay: 0.28)

            Button(action: onCreateAccount) {
                Text("Create Account")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(HHColor.primaryGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                    .hhPrimaryShadow()
            }
            .buttonStyle(HHPressStyle())
            .padding(.top, 26)
            .hhAppear(delay: 0.36)

            Button(action: onLogIn) {
                Text("I already have an account")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 19, style: .continuous)
                            .stroke(HHColor.outlineBorder, lineWidth: 1)
                    )
            }
            .buttonStyle(HHPressStyle())
            .padding(.top, 10)
            .padding(.bottom, 12)
            .hhAppear(delay: 0.42)
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(HHColor.background.ignoresSafeArea())
    }

    private var billCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("TOTAL BILL")
                    .font(.system(size: 12, weight: .semibold))
                    .tracking(1)
                    .foregroundColor(HHColor.textMuted)
                Spacer()
                Text("Samgyup Night")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(HHColor.textFaint)
            }

            (Text("\u{20B1}2,396").foregroundColor(HHColor.textPrimary)
             + Text(".00").font(.system(size: 28, weight: .bold)).foregroundColor(HHColor.textFaint))
                .font(.system(size: 44, weight: .bold))
                .tracking(-1.5)
                .padding(.top, 8)

            DashedDivider()
                .padding(.horizontal, -20)
                .padding(.top, 18)
                .padding(.bottom, 16)

            HStack {
                Text("SPLIT 4 WAYS")
                    .font(.system(size: 12, weight: .semibold))
                    .tracking(1)
                    .foregroundColor(HHColor.textMuted)
                Spacer()
                HStack(spacing: 5) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                    Text("Adds up")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(HHColor.primaryGreen)
            }
            .padding(.bottom, 12)

            HStack(spacing: 7) {
                ForEach(Array(sample.enumerated()), id: \.offset) { index, person in
                    VStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(person.color)
                            .frame(height: 58)
                            .overlay(
                                Text(person.initial)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(HHColor.avatarText)
                            )
                        Text("\u{20B1}599")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(HHColor.textPrimary)
                    }
                    .frame(maxWidth: .infinity)
                    .hhAppear(delay: 0.32 + Double(index) * 0.06)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 18)
        .background(Color.white)
        .clipShape(UnevenRoundedRectangle(
            topLeadingRadius: 24, bottomLeadingRadius: 8,
            bottomTrailingRadius: 8, topTrailingRadius: 24,
            style: .continuous))
        .hhFloatingCardShadow()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Example: a 2,396 peso Samgyup Night bill split four ways, 599 pesos each.")
    }
}

/// Small green dot + "HATI-HATI" wordmark used at the top of Welcome and Sign In.
struct BrandMark: View {
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(HHColor.primaryGreen)
                .frame(width: 8, height: 8)
            Text("HATI-HATI")
                .font(.system(size: 15, weight: .bold))
                .tracking(0.3)
                .foregroundColor(HHColor.primaryGreen)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Hati-Hati")
    }
}

/// Receipt-style dashed line across the bill card.
struct DashedDivider: View {
    var body: some View {
        GeometryReader { geo in
            Path { path in
                path.move(to: CGPoint(x: 0, y: 1))
                path.addLine(to: CGPoint(x: geo.size.width, y: 1))
            }
            .stroke(HHColor.outlineBorder, style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
        }
        .frame(height: 2)
    }
}

/// Slight shrink on press, like the design's buttons.
struct HHPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

#Preview {
    WelcomeView(onCreateAccount: {}, onLogIn: {})
}
