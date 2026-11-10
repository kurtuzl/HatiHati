import SwiftUI

/// "Reset Password" sheet: enter your email, then a "check your inbox" state.
/// Sends a real reset link through Firebase Auth.
struct ForgotPasswordSheet: View {
    @EnvironmentObject var store: SplitStore
    @State var email: String
    @Environment(\.dismiss) private var dismiss

    @State private var sent = false
    @State private var sending = false
    @State private var errorMessage: String?

    private var emailIsValid: Bool {
        email.trimmingCharacters(in: .whitespaces)
            .range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#, options: .regularExpression) != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetGrabber()
            SheetTitle(
                title: "Reset Password",
                subtitle: sent
                    ? "Check your inbox. We sent a reset link to \(email.trimmingCharacters(in: .whitespaces))."
                    : "Enter the email you signed up with and we\u{2019}ll send you a link to reset your password."
            )

            if sent {
                Circle()
                    .fill(HHColor.pillGreenBg)
                    .frame(width: 64, height: 64)
                    .overlay(
                        Image(systemName: "envelope.badge")
                            .font(.system(size: 26))
                            .foregroundColor(HHColor.primaryGreen)
                    )
                    .padding(.top, 18)
                    .accessibilityHidden(true)

                PrimaryButton(title: "Back to Log In", height: 52) { dismiss() }
                    .padding(.top, 20)
                SecondaryTextButton(title: "Use a different email", color: HHColor.primaryGreen) {
                    withAnimation { sent = false }
                }
                .padding(.top, 4)
            } else {
                HHInputBox(icon: "envelope", background: .white) {
                    TextField("you@example.com", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .onChange(of: email) { _, _ in errorMessage = nil }
                }
                .padding(.top, 18)

                if let errorMessage {
                    InlineError(message: errorMessage)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                PrimaryButton(title: sending ? "Sending\u{2026}" : "Send Reset Link", height: 52) {
                    guard emailIsValid else {
                        errorMessage = "Enter a valid email address."
                        return
                    }
                    guard !sending else { return }
                    sending = true
                    Task {
                        let failure = await store.sendPasswordReset(email: email.trimmingCharacters(in: .whitespaces))
                        sending = false
                        if let failure {
                            errorMessage = failure
                        } else {
                            withAnimation { sent = true }
                        }
                    }
                }
                .padding(.top, 16)
                SecondaryTextButton(title: "Cancel") { dismiss() }
                    .padding(.top, 4)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .hhSheet([.medium])
    }
}

#Preview {
    Text("Preview").sheet(isPresented: .constant(true)) {
        ForgotPasswordSheet(email: "kurt@example.com")
            .environmentObject(SplitStore())
    }
}
