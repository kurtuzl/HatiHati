import SwiftUI

/// About Hati-Hati: logo, tagline, what the app does, version and credits.
/// The logo is the "HatiHatiLogo" image in Assets.xcassets.
struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ScreenHeader(title: "About")

                VStack(spacing: 10) {
                    Image("HatiHatiLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 180, height: 180)
                        .accessibilityLabel("Hati-Hati")
                    Text("Split expenses. Keep track. Stay friends.")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(HHColor.textSecondary)
                }
                .padding(.top, 10)

                Text("Hati-Hati keeps barkada expenses simple. Add the bill, add your friends, and we do the math \u{2014} equally or with custom amounts \u{2014} so nobody\u{2019}s left guessing who owes what.")
                    .font(.system(size: 15))
                    .foregroundColor(HHColor.textBody)
                    .lineSpacing(4)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .hhCardShadow()
                    .padding(.top, 20)

                VStack(spacing: 0) {
                    infoRow("Version", "1.0.0 (Build 12)")
                    Rectangle().fill(HHColor.divider).frame(height: 1).padding(.leading, 16)
                    infoRow("Made by", "Team Hati-Hati \u{00B7} Manila")
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .hhCardShadow()
                .padding(.top, 12)

                Text("\u{00A9} 2026 Hati-Hati. Salamat sa pagsplit! \u{1F49A}")
                    .font(.system(size: 12.5))
                    .foregroundColor(HHColor.textFaint)
                    .padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .background(HHColor.background)
        .navigationBarHidden(true)
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(HHColor.textPrimary)
            Spacer()
            Text(value)
                .font(.system(size: 14.5))
                .foregroundColor(HHColor.textMuted)
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
    }
}

#Preview {
    NavigationStack {
        AboutView()
    }
}
