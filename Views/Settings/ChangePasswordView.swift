import SwiftUI

/// Change Password: current, new (8+ characters with a number or symbol) and
/// confirm, then a "Password Updated" screen. Updates the real Firebase
/// Auth password after re-checking the current one.
struct ChangePasswordView: View {
    @EnvironmentObject var store: SplitStore
    @Environment(\.dismiss) private var dismiss

    @State private var current = ""
    @State private var newPassword = ""
    @State private var confirm = ""
    @State private var showPasswords = false
    @State private var errorMessage: String?
    @State private var done = false
    @State private var saving = false
    @State private var showForgot = false

    private var passwordsMatch: Bool {
        newPassword.count >= 8 && newPassword == confirm
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(title: "Change Password") {
                    if !done {
                        Button(showPasswords ? "Hide" : "Show") { showPasswords.toggle() }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(HHColor.primaryGreen)
                    }
                }

                if done {
                    doneState
                        .transition(.opacity)
                } else {
                    form
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(HHColor.background)
        .navigationBarHidden(true)
        .sheet(isPresented: $showForgot) {
            ForgotPasswordSheet(email: store.userEmail)
        }
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Use at least 8 characters with a number or symbol. You\u{2019}ll stay logged in on this device.")
                .font(.system(size: 13.5))
                .foregroundColor(HHColor.textMuted)
                .lineSpacing(3)
                .padding(.horizontal, 4)
                .padding(.top, 6)

            FieldLabel(text: "CURRENT PASSWORD", top: 18)
            HHInputBox(icon: "lock", background: .white) {
                passwordField("Enter current password", text: $current, contentType: .password)
            }

            FieldLabel(text: "NEW PASSWORD")
            HHInputBox(icon: "lock", background: .white) {
                passwordField("At least 8 characters", text: $newPassword, contentType: .newPassword)
            }
            StrengthMeter(password: newPassword, minimum: 8)
                .padding(.horizontal, 4)
                .padding(.top, 10)

            FieldLabel(text: "CONFIRM NEW PASSWORD")
            HHInputBox(icon: "lock", background: .white) {
                passwordField("Re-enter new password", text: $confirm, contentType: .newPassword)
                if passwordsMatch {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(HHColor.primaryGreen)
                        .accessibilityLabel("Passwords match")
                }
            }

            if let errorMessage {
                ErrorBanner(message: errorMessage)
                    .padding(.top, 14)
            }

            PrimaryButton(title: saving ? "Updating\u{2026}" : "Update Password", action: submit)
                .padding(.top, 20)

            SecondaryTextButton(title: "Forgot current password?", color: HHColor.primaryGreen) {
                showForgot = true
            }
            .padding(.top, 4)
        }
    }

    private var doneState: some View {
        VStack(spacing: 10) {
            Circle()
                .fill(HHColor.primaryGreen)
                .frame(width: 80, height: 80)
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)
                )
                .padding(.top, 40)
                .accessibilityHidden(true)
            Text("Password Updated")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(HHColor.textPrimary)
                .padding(.top, 8)
            Text("Use your new password the next time you log in.")
                .font(.system(size: 14))
                .foregroundColor(HHColor.textMuted)
                .multilineTextAlignment(.center)
            PrimaryButton(title: "Back to Settings", height: 52) { dismiss() }
                .padding(.top, 20)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func passwordField(_ placeholder: String, text: Binding<String>, contentType: UITextContentType) -> some View {
        Group {
            if showPasswords {
                TextField(placeholder, text: text)
            } else {
                SecureField(placeholder, text: text)
            }
        }
        .textContentType(contentType)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .onChange(of: text.wrappedValue) { _, _ in errorMessage = nil }
    }

    private func submit() {
        let problem: String?
        if current.isEmpty {
            problem = "Enter your current password."
        } else if newPassword.count < 8 {
            problem = "New password must be at least 8 characters."
        } else if !newPassword.contains(where: { !$0.isLetter }) {
            problem = "Add at least one number or symbol."
        } else if newPassword == current {
            problem = "New password must be different from your current one."
        } else if newPassword != confirm {
            problem = "New passwords do not match."
        } else {
            problem = nil
        }

        if let problem {
            withAnimation(.easeOut(duration: 0.2)) { errorMessage = problem }
            return
        }

        guard !saving else { return }
        saving = true
        Task {
            let failure = await store.changePassword(current: current, new: newPassword)
            saving = false
            if let failure {
                withAnimation(.easeOut(duration: 0.2)) { errorMessage = failure }
                return
            }
            current = ""
            newPassword = ""
            confirm = ""
            withAnimation(.easeOut(duration: 0.25)) { done = true }
        }
    }
}

#Preview {
    NavigationStack {
        ChangePasswordView()
    }
    .environmentObject(SplitStore())
}
