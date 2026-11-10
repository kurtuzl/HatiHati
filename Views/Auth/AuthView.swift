import SwiftUI

/// Log In / Create Account, matching the redesigned Sign In screen:
/// brand mark, two-tone headline, a white card with a sliding tab pill,
/// and fields that animate in when you switch tabs.
struct AuthView: View {
    @EnvironmentObject var store: SplitStore

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showPassword = false
    @State private var rememberMe = true
    @State private var errorMessage: String?
    @State private var showForgotInfo = false
    @State private var isSubmitting = false

    @Namespace private var tabPill
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var mode: AuthMode { store.authMode }
    private var isSignup: Bool { mode == .signup }

    private var emailIsValid: Bool {
        let trimmed = email.trimmingCharacters(in: .whitespaces)
        return trimmed.range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#, options: .regularExpression) != nil
    }

    private var passwordsMatch: Bool {
        password.count >= 6 && password == confirmPassword
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    BrandMark()
                        .hhAppear(delay: 0)
                    headline
                        .padding(.top, 34)
                }
                .padding(.horizontal, 24)

                formCard
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .hhAppear(delay: 0.24)

                switchRow
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)

                HStack(spacing: 6) {
                    Image(systemName: "shield")
                        .font(.system(size: 11))
                    Text("Your splits stay private to you and your group")
                        .font(.system(size: 11.5, weight: .medium))
                }
                .foregroundColor(HHColor.textFaint)
                .frame(maxWidth: .infinity)
                .padding(.top, 14)
                .padding(.bottom, 30)
            }
            .padding(.top, 10)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(HHColor.background.ignoresSafeArea())
        .sheet(isPresented: $showForgotInfo) {
            ForgotPasswordSheet(email: email)
        }
    }

    // MARK: - Headline (slides in from the side of the tab you picked)

    private var headline: some View {
        ZStack(alignment: .topLeading) {
            if isSignup {
                headlineText(
                    title: "Start splitting.",
                    accent: "Stay friends.",
                    body: "Create your account to track shares and payments for every barkada expense."
                )
                .transition(slide(fromLeading: false))
            } else {
                headlineText(
                    title: "Welcome back.",
                    accent: "Your barkada awaits.",
                    body: "Log in to pick up open splits, see who has paid, and browse your history."
                )
                .transition(slide(fromLeading: true))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func headlineText(title: String, accent: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            (Text(title + "\n").foregroundColor(HHColor.textPrimary)
             + Text(accent).foregroundColor(HHColor.primaryGreen))
                .font(.system(size: 34, weight: .bold))
                .tracking(-1)
                .fixedSize(horizontal: false, vertical: true)
            Text(body)
                .font(.system(size: 15.5))
                .foregroundColor(HHColor.textSecondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Log In content comes in from the left, Create Account from the right.
    private func slide(fromLeading: Bool) -> AnyTransition {
        .asymmetric(
            insertion: .offset(x: fromLeading ? -22 : 22).combined(with: .opacity),
            removal: .opacity.animation(.easeOut(duration: 0.12))
        )
    }

    // MARK: - Card

    private var formCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            tabSwitcher

            if isSignup {
                VStack(alignment: .leading, spacing: 0) {
                    fieldLabel("FULL NAME", top: 20)
                    inputBox(icon: "person") {
                        TextField("Kurt Santos", text: $name)
                            .textContentType(.name)
                            .textInputAutocapitalization(.words)
                            .onChange(of: name) { _, _ in errorMessage = nil }
                    }
                }
                .transition(dropIn)
            }

            fieldLabel("EMAIL", top: 18)
            inputBox(icon: "envelope") {
                TextField("you@example.com", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .onChange(of: email) { _, _ in errorMessage = nil }
                if emailIsValid {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(HHColor.primaryGreen)
                        .transition(.scale.combined(with: .opacity))
                }
            }

            fieldLabel("PASSWORD", top: 18)
            inputBox(icon: "lock") {
                passwordField(isSignup ? "At least 6 characters" : "\u{2022}\u{2022}\u{2022}\u{2022}\u{2022}\u{2022}\u{2022}\u{2022}", text: $password)
                Button(showPassword ? "Hide" : "Show") { showPassword.toggle() }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(HHColor.primaryGreen)
            }

            if isSignup {
                VStack(alignment: .leading, spacing: 0) {
                    strengthMeter
                        .padding(.top, 10)
                        .padding(.horizontal, 4)
                    fieldLabel("CONFIRM PASSWORD", top: 18)
                    inputBox(icon: "lock") {
                        passwordField("Re-enter password", text: $confirmPassword)
                        if passwordsMatch {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(HHColor.primaryGreen)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                }
                .transition(dropIn)
            } else {
                rememberRow
                    .padding(.top, 14)
                    .transition(slide(fromLeading: true))
            }

            if let message = errorMessage {
                HStack(spacing: 7) {
                    Image(systemName: "exclamationmark.circle")
                        .font(.system(size: 14))
                    Text(message)
                        .font(.system(size: 12.5, weight: .medium))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .foregroundColor(HHColor.error)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(HHColor.errorBg)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                .padding(.top, 14)
                .transition(.opacity)
            }

            Button(action: submit) {
                HStack(spacing: 9) {
                    if isSubmitting {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text(isSignup ? "Create Account" : "Log In")
                            .font(.system(size: 16.5, weight: .semibold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 15, weight: .semibold))
                    }
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(HHColor.primaryGreen)
                .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                .shadow(color: HHColor.primaryGreen.opacity(0.24), radius: 14, x: 0, y: 10)
            }
            .buttonStyle(HHPressStyle())
            .disabled(isSubmitting)
            .padding(.top, 18)

            if isSignup {
                (Text("By creating an account you agree to our ")
                 + Text("Terms of Service").fontWeight(.semibold).foregroundColor(HHColor.primaryGreen)
                 + Text(" and ")
                 + Text("Privacy Policy").fontWeight(.semibold).foregroundColor(HHColor.primaryGreen)
                 + Text("."))
                    .font(.system(size: 11.5))
                    .foregroundColor(HHColor.textFaint)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 13)
                    .transition(.opacity)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 16)
        .padding(.bottom, 18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .hhFloatingCardShadow()
    }

    /// Fields that only belong to Create Account drop in from just above.
    private var dropIn: AnyTransition {
        .asymmetric(
            insertion: .offset(y: -10)
                .combined(with: .scale(scale: 0.98, anchor: .top))
                .combined(with: .opacity),
            removal: .opacity.animation(.easeOut(duration: 0.12))
        )
    }

    // MARK: - Tabs with a sliding white pill

    private var tabSwitcher: some View {
        HStack(spacing: 4) {
            tabButton("Log In", target: .login)
            tabButton("Create Account", target: .signup)
        }
        .padding(4)
        .background(HHColor.authSegmentBg)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func tabButton(_ title: String, target: AuthMode) -> some View {
        let selected = mode == target
        return Button {
            switchMode(to: target)
        } label: {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(selected ? HHColor.primaryGreen : HHColor.textMuted)
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background {
                    if selected {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.white)
                            .shadow(color: HHColor.textPrimary.opacity(0.1), radius: 3, x: 0, y: 2)
                            .matchedGeometryEffect(id: "pill", in: tabPill)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func switchMode(to target: AuthMode) {
        guard target != mode else { return }
        let animation: Animation? = reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.78)
        withAnimation(animation) {
            store.authMode = target
            errorMessage = nil
            password = ""
            confirmPassword = ""
        }
    }

    // MARK: - Pieces

    private func fieldLabel(_ text: String, top: CGFloat) -> some View {
        Text(text)
            .font(.system(size: 11.5, weight: .semibold))
            .tracking(0.7)
            .foregroundColor(HHColor.textMuted)
            .padding(.horizontal, 4)
            .padding(.top, top)
            .padding(.bottom, 7)
    }

    private func inputBox<Content: View>(icon: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundColor(HHColor.iconMuted)
                .frame(width: 18)
            content()
        }
        .font(.system(size: 15.5, weight: .medium))
        .foregroundColor(HHColor.textPrimary)
        .padding(.horizontal, 14)
        .frame(height: 52)
        .background(HHColor.inputBg)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(HHColor.inputBorder, lineWidth: 1)
        )
        .animation(.easeOut(duration: 0.2), value: emailIsValid)
        .animation(.easeOut(duration: 0.2), value: passwordsMatch)
    }

    @ViewBuilder
    private func passwordField(_ placeholder: String, text: Binding<String>) -> some View {
        Group {
            if showPassword {
                TextField(placeholder, text: text)
            } else {
                SecureField(placeholder, text: text)
            }
        }
        .textContentType(isSignup ? UITextContentType.newPassword : UITextContentType.password)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .onChange(of: text.wrappedValue) { _, _ in errorMessage = nil }
    }

    private var strengthMeter: some View {
        let length = password.count
        let hasNonLetter = password.contains { !$0.isLetter }
        let strong = length >= 10 && hasNonLetter
        let label = length == 0 ? "" : (length < 6 ? "Weak" : (strong ? "Strong" : "Good"))
        return HStack(spacing: 5) {
            bar(length >= 1 ? HHColor.strengthWeak : HHColor.strengthTrack)
            bar(length >= 6 ? HHColor.primaryGreen : HHColor.strengthTrack)
            bar(strong ? HHColor.primaryGreen : HHColor.strengthTrack)
            Text(label)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundColor(HHColor.textMuted)
                .frame(minWidth: 44, alignment: .trailing)
                .padding(.leading, 4)
        }
        .animation(.easeOut(duration: 0.2), value: length)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label.isEmpty ? "Password strength" : "Password strength: \(label)")
    }

    private func bar(_ color: Color) -> some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(height: 4)
            .frame(maxWidth: .infinity)
    }

    private var rememberRow: some View {
        HStack {
            Button {
                rememberMe.toggle()
            } label: {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(rememberMe ? HHColor.primaryGreen : Color.clear)
                        .frame(width: 20, height: 20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(rememberMe ? HHColor.primaryGreen : HHColor.checkboxBorder, lineWidth: 1.6)
                        )
                        .overlay(
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white)
                                .opacity(rememberMe ? 1 : 0)
                        )
                    Text("Remember me")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(HHColor.textBody)
                }
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(rememberMe ? .isSelected : [])

            Spacer()

            Button("Forgot password?") { showForgotInfo = true }
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(HHColor.primaryGreen)
        }
    }

    private var switchRow: some View {
        HStack(spacing: 6) {
            Text(isSignup ? "Already have an account?" : "New to Hati-Hati?")
                .foregroundColor(HHColor.textMuted)
            Button(isSignup ? "Log in" : "Create an account") {
                switchMode(to: isSignup ? .login : .signup)
            }
            .fontWeight(.semibold)
            .foregroundColor(HHColor.primaryGreen)
        }
        .font(.system(size: 13.5))
    }

    // MARK: - Submit (same rules as the design)

    private func submit() {
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)
        var problem: String?
        if isSignup && name.trimmingCharacters(in: .whitespaces).isEmpty {
            problem = "Please enter your name."
        } else if !emailIsValid {
            problem = "Enter a valid email address."
        } else if password.count < 6 {
            problem = "Password must be at least 6 characters."
        } else if isSignup && password != confirmPassword {
            problem = "Passwords do not match."
        }

        if let problem {
            withAnimation(.easeOut(duration: 0.2)) { errorMessage = problem }
            return
        }

        // Firebase Auth does the real check; errors come back as a message.
        isSubmitting = true
        Task {
            let failure: String?
            if isSignup {
                failure = await store.signUp(name: name, email: trimmedEmail, password: password)
            } else {
                failure = await store.logIn(email: trimmedEmail, password: password)
            }
            isSubmitting = false
            if let failure {
                withAnimation(.easeOut(duration: 0.2)) { errorMessage = failure }
            } else {
                password = ""
                confirmPassword = ""
            }
        }
    }
}

#Preview {
    AuthView()
        .environmentObject(SplitStore())
}
