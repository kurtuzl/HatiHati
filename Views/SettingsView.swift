import SwiftUI

/// Settings tab, matching the design: profile, preferences, notifications,
/// about and account. Delete Account opens `DeleteAccountDialog`, which
/// ContentView shows above the tab bar so the whole screen is dimmed.
struct SettingsView: View {
    @EnvironmentObject var store: SplitStore
    @State private var showLogoutConfirm = false
    @State private var showCurrency = false
    @State private var showTime = false
    @State private var legalTab: LegalTab?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Settings")
                    .font(.system(size: 30, weight: .bold))
                    .tracking(-0.6)
                    .foregroundColor(HHColor.textPrimary)
                    .padding(.bottom, 16)

                NavigationLink {
                    ProfileView()
                } label: {
                    profileCard
                }
                .buttonStyle(.plain)

                sectionTitle("Preferences")
                card {
                    NavigationLink {
                        SavedFriendsView()
                    } label: {
                        row(icon: "person.2", title: "Saved Friends") {
                            valueText("\(store.friends.count)")
                            chevron
                        }
                    }
                    .buttonStyle(.plain)

                    rowDivider

                    Button { showCurrency = true } label: {
                        row(iconText: store.currency.symbol, title: "Currency") {
                            valueText("\(store.currency.name) (\(store.currency.symbol))")
                            chevron
                        }
                    }
                    .buttonStyle(.plain)

                    rowDivider

                    row(icon: "person.3", title: "Default People") {
                        HStack(spacing: 10) {
                            stepButton("minus", label: "Fewer people") {
                                store.defaultPeopleCount = max(2, store.defaultPeopleCount - 1)
                            }
                            Text("\(store.defaultPeopleCount)")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(HHColor.textPrimary)
                                .frame(minWidth: 16)
                            stepButton("plus", label: "More people") {
                                store.defaultPeopleCount = min(12, store.defaultPeopleCount + 1)
                            }
                        }
                    }
                }

                sectionTitle("Notifications")
                card {
                    row(icon: "bell", title: "Split Reminders") {
                        HHToggle(isOn: $store.remindersOn, label: "Split Reminders")
                    }
                    rowDivider
                    row(icon: "calendar", title: "Weekly Summary") {
                        HHToggle(isOn: $store.weeklySummaryOn, label: "Weekly Summary")
                    }
                    if store.remindersOn {
                        rowDivider
                        row(icon: "clock", title: "Reminder Time") {
                            Button(store.reminderTimeLabel) { showTime = true }
                                .font(.system(size: 14.5, weight: .medium))
                                .foregroundColor(HHColor.primaryGreen)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 5)
                                .background(HHColor.pillGreenBgLight)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                }
                .animation(.easeOut(duration: 0.2), value: store.remindersOn)

                sectionTitle("About")
                card {
                    Button { legalTab = .terms } label: {
                        row(icon: "doc.text", title: "Terms of Service") { chevron }
                    }
                    .buttonStyle(.plain)
                    rowDivider
                    Button { legalTab = .privacy } label: {
                        row(icon: "lock.shield", title: "Privacy Policy") { chevron }
                    }
                    .buttonStyle(.plain)
                    rowDivider
                    NavigationLink {
                        AboutView()
                    } label: {
                        row(icon: "heart", title: "About Hati-Hati") { chevron }
                    }
                    .buttonStyle(.plain)
                    rowDivider
                    row(icon: "info.circle", title: "Version") {
                        valueText("1.0.0")
                    }
                }

                sectionTitle("Account")
                card {
                    NavigationLink {
                        ChangePasswordView()
                    } label: {
                        row(icon: "key", title: "Change Password") { chevron }
                    }
                    .buttonStyle(.plain)

                    rowDivider

                    Button { showLogoutConfirm = true } label: {
                        row(icon: "rectangle.portrait.and.arrow.right", title: "Log Out") { chevron }
                    }
                    .buttonStyle(.plain)

                    rowDivider

                    Button {
                        withAnimation(.easeOut(duration: 0.18)) {
                            store.isDeleteAccountPresented = true
                        }
                    } label: {
                        row(icon: "trash", title: "Delete Account", destructive: true) { chevron }
                    }
                    .buttonStyle(.plain)
                }

                Text("Deleting your account permanently removes your splits and history from this device.")
                    .font(.system(size: 12))
                    .foregroundColor(HHColor.textFaint)
                    .lineSpacing(3)
                    .padding(.horizontal, 6)
                    .padding(.top, 10)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(HHColor.background)
        .navigationBarHidden(true)
        .confirmationDialog("Log out of Hati-Hati?", isPresented: $showLogoutConfirm, titleVisibility: .visible) {
            Button("Log Out") { store.logOut() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Your saved splits stay on this device. Sign back in anytime.")
        }
        .sheet(isPresented: $showCurrency) {
            CurrencySheet()
        }
        .sheet(isPresented: $showTime) {
            ReminderTimeSheet()
        }
        .sheet(item: $legalTab) { tab in
            LegalSheet(tab: tab)
        }
    }

    // MARK: - Pieces

    private var profileCard: some View {
        HStack(spacing: 13) {
            AvatarView(initial: String(store.userName.first ?? "?").uppercased(), index: 1, size: 44, photo: store.profilePhoto)
            VStack(alignment: .leading, spacing: 2) {
                Text(store.userName.isEmpty ? "Your profile" : store.userName)
                    .font(.system(size: 16.5, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                Text(store.userEmail)
                    .font(.system(size: 12.5))
                    .foregroundColor(HHColor.textMuted)
                    .lineLimit(1)
            }
            Spacer()
            chevron
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .hhCardShadow()
        .contentShape(Rectangle())
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(HHColor.textSecondary)
            .padding(.horizontal, 4)
            .padding(.top, 22)
            .padding(.bottom, 8)
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .hhCardShadow()
    }

    private func row<Trailing: View>(
        icon: String? = nil,
        iconText: String? = nil,
        title: String,
        destructive: Bool = false,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(destructive ? HHColor.errorBg : HHColor.pillGreenBgLight)
                .frame(width: 30, height: 30)
                .overlay {
                    if let iconText {
                        Text(iconText)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(HHColor.primaryGreen)
                    } else if let icon {
                        Image(systemName: icon)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(destructive ? HHColor.delete : HHColor.primaryGreen)
                    }
                }
                .accessibilityHidden(true)
            Text(title)
                .font(.system(size: 15.5, weight: .medium))
                .foregroundColor(destructive ? HHColor.delete : HHColor.textPrimary)
            Spacer()
            trailing()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }

    private func valueText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 14.5))
            .foregroundColor(HHColor.textMuted)
            .lineLimit(1)
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(HHColor.divider)
            .frame(height: 1)
            .padding(.leading, 58)
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(HHColor.textFaint)
    }

    private func stepButton(_ icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(HHColor.textPrimary)
                .frame(width: 30, height: 30)
                .background(HHColor.neutralButtonBg)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

extension LegalTab: Identifiable {
    var id: Self { self }
}

/// "Delete your account?" popup. The Delete Account button stays disabled
/// until the user types DELETE (capital letters, spaces around it ignored).
struct DeleteAccountDialog: View {
    @EnvironmentObject var store: SplitStore
    @State private var confirmText = ""
    @FocusState private var fieldFocused: Bool

    private var isConfirmed: Bool {
        confirmText.trimmingCharacters(in: .whitespaces) == "DELETE"
    }

    private var message: String {
        store.splits.isEmpty
            ? "Your profile will be permanently erased. This can\u{2019}t be undone."
            : "\(store.splits.count) saved splits and your profile will be permanently erased. This can\u{2019}t be undone."
    }

    var body: some View {
        ZStack {
            HHColor.scrim
                .ignoresSafeArea()
                .onTapGesture { close() }
                .accessibilityHidden(true)

            VStack(spacing: 0) {
                Circle()
                    .fill(HHColor.errorBg)
                    .frame(width: 52, height: 52)
                    .overlay(
                        Image(systemName: "exclamationmark.circle")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(HHColor.delete)
                    )
                    .padding(.bottom, 14)
                    .accessibilityHidden(true)

                Text("Delete your account?")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)

                Text(message)
                    .font(.system(size: 14))
                    .foregroundColor(HHColor.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.top, 8)

                (Text("Type ")
                 + Text("DELETE")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(HHColor.error)
                 + Text(" to confirm"))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(HHColor.textBody)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 16)
                    .accessibilityLabel("Type DELETE to confirm")

                HStack(spacing: 8) {
                    TextField("DELETE", text: $confirmText)
                        .font(.system(size: 15.5, weight: .semibold, design: .monospaced))
                        .tracking(1.8)
                        .foregroundColor(HHColor.textPrimary)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .focused($fieldFocused)
                        .submitLabel(.done)
                        .onSubmit { if isConfirmed { confirm() } }
                        .accessibilityLabel("Type DELETE to confirm")
                    if isConfirmed {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(HHColor.delete)
                            .transition(.scale.combined(with: .opacity))
                            .accessibilityHidden(true)
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(isConfirmed ? HHColor.delete : HHColor.outlineBorder, lineWidth: 1.5)
                )
                .padding(.top, 7)

                Button(action: confirm) {
                    Text("Delete Account")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(isConfirmed ? .white : HHColor.deleteDisabledFg)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(isConfirmed ? HHColor.delete : HHColor.deleteDisabledBg)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(!isConfirmed)
                .padding(.top, 14)

                Button(action: close) {
                    Text("Keep My Account")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(HHColor.primaryGreen)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                }
                .buttonStyle(.plain)
                .padding(.top, 8)
            }
            .padding(.horizontal, 22)
            .padding(.top, 24)
            .padding(.bottom, 18)
            .background(HHColor.background)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 34)
            .animation(.easeOut(duration: 0.15), value: isConfirmed)
        }
        .onAppear { confirmText = "" }
    }

    private func close() {
        fieldFocused = false
        withAnimation(.easeOut(duration: 0.18)) {
            store.isDeleteAccountPresented = false
        }
    }

    private func confirm() {
        guard isConfirmed else { return }
        fieldFocused = false
        withAnimation(.easeInOut(duration: 0.3)) {
            store.deleteAccount()
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .environmentObject(SplitStore())
}
