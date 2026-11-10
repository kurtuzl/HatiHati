import SwiftUI

enum LegalTab: Hashable {
    case terms, privacy
}

/// Terms of Service / Privacy Policy, switchable at the top.
struct LegalSheet: View {
    @State var tab: LegalTab
    @Environment(\.dismiss) private var dismiss
    @Namespace private var pill

    private let terms: [(String, String)] = [
        ("1. Using Hati-Hati", "Hati-Hati helps you record shared expenses and keep track of who has paid. It does not send, receive, or hold money, and it is not a payment service."),
        ("2. Your account", "You are responsible for activity on your account and for keeping your password secure. Please give accurate information when you sign up."),
        ("3. Your content", "Split names, amounts, notes, friend names, and receipt photos you add belong to you. You allow us to store and display them so the app can work for you."),
        ("4. Accuracy", "Calculations are provided as a convenience. Please double-check totals and individual amounts before settling up with friends."),
        ("5. Acceptable use", "Do not use Hati-Hati for unlawful purposes, to harass others, or to interfere with the service."),
        ("6. Ending your account", "You can delete your account at any time from Settings. Deleting your account permanently removes your splits and profile."),
        ("7. Changes", "We may update these terms. If changes are significant, we will let you know in the app before they take effect.")
    ]

    private let privacy: [(String, String)] = [
        ("What we collect", "Your name, email, and the splits you create, including amounts, notes, dates, friend names, and any receipt photos you attach."),
        ("How we use it", "Only to run Hati-Hati: calculating shares, tracking payments, showing your history, and sending reminders you turn on. We never sell your data."),
        ("Your friends\u{2019} information", "Names you add are stored in your account only. Hati-Hati does not contact your friends or create accounts for them."),
        ("Notifications", "Split Reminders and Weekly Summary are only sent if you enable them, and you can turn them off any time in Settings."),
        ("Storage and security", "Your data is encrypted in transit and at rest. Receipt photos are stored privately and are visible only to you."),
        ("Your choices", "You can edit your profile, delete individual splits, or delete your account. Deleting your account erases all of your data.")
    ]

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                HStack {
                    Color.clear.frame(width: 50, height: 1)
                    Spacer()
                    Text("Legal")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(HHColor.textPrimary)
                    Spacer()
                    Button("Done") { dismiss() }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(HHColor.primaryGreen)
                        .frame(width: 50, alignment: .trailing)
                }
                HStack(spacing: 4) {
                    tabButton("Terms of Service", .terms)
                    tabButton("Privacy Policy", .privacy)
                }
                .padding(4)
                .background(HHColor.authSegmentBg)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 12)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(tab == .terms ? "Terms of Service" : "Privacy Policy")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(HHColor.textPrimary)
                    Text("Last updated September 1, 2026")
                        .font(.system(size: 12.5))
                        .foregroundColor(HHColor.textMuted)
                        .padding(.top, 4)

                    ForEach(tab == .terms ? terms : privacy, id: \.0) { heading, body in
                        VStack(alignment: .leading, spacing: 5) {
                            Text(heading)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(HHColor.textPrimary)
                            Text(body)
                                .font(.system(size: 14))
                                .foregroundColor(HHColor.textSecondary)
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.top, 18)
                    }

                    Text("Questions? Email support@hatihati.app")
                        .font(.system(size: 13))
                        .foregroundColor(HHColor.textMuted)
                        .padding(.top, 24)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 22)
                .padding(.bottom, 30)
            }
        }
        .hhSheet([.large])
    }

    private func tabButton(_ title: String, _ value: LegalTab) -> some View {
        let selected = tab == value
        return Button {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.8)) { tab = value }
        } label: {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(selected ? HHColor.primaryGreen : HHColor.textMuted)
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background {
                    if selected {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.white)
                            .shadow(color: HHColor.textPrimary.opacity(0.1), radius: 3, x: 0, y: 2)
                            .matchedGeometryEffect(id: "pill", in: pill)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

#Preview {
    Text("Preview").sheet(isPresented: .constant(true)) {
        LegalSheet(tab: .terms)
    }
}
