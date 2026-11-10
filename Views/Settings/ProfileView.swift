import SwiftUI

/// Profile: photo, stats, name and email. Save is enabled only when something
/// changed and both fields are valid.
struct ProfileView: View {
    @EnvironmentObject var store: SplitStore

    @State private var name = ""
    @State private var email = ""
    @State private var photo: Data? = nil
    @State private var loaded = false
    @State private var triedToSave = false
    @State private var justSaved = false

    private static let memberFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f
    }()

    private var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }
    private var trimmedEmail: String { email.trimmingCharacters(in: .whitespaces) }

    private var nameError: String {
        if trimmedName.isEmpty { return "Name is required." }
        if trimmedName.count < 2 { return "Name is too short." }
        return ""
    }

    private var emailError: String {
        if trimmedEmail.isEmpty { return "Email is required to log in." }
        if trimmedEmail.range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#, options: .regularExpression) == nil {
            return "Enter a valid email address."
        }
        return ""
    }

    private var isDirty: Bool {
        trimmedName != store.userName || trimmedEmail != store.userEmail || photo != store.profilePhoto
    }

    private var isValid: Bool { nameError.isEmpty && emailError.isEmpty }
    private var showErrors: Bool { triedToSave || isDirty }
    private var emailChanged: Bool { trimmedEmail != store.userEmail }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(title: "Profile")

                header
                    .padding(.top, 10)

                stats
                    .padding(.top, 18)

                FieldLabel(text: "FULL NAME", top: 22)
                HHInputBox(icon: "person",
                           borderColor: showErrors && !nameError.isEmpty ? Color(hex: "E7A99F") : HHColor.inputBorder,
                           background: .white) {
                    TextField("Your name", text: $name)
                        .textContentType(.name)
                        .textInputAutocapitalization(.words)
                        .onChange(of: name) { _, _ in justSaved = false }
                }
                if showErrors && !nameError.isEmpty {
                    InlineError(message: nameError)
                }

                FieldLabel(text: "EMAIL")
                HHInputBox(icon: "envelope",
                           borderColor: showErrors && !emailError.isEmpty ? Color(hex: "E7A99F") : HHColor.inputBorder,
                           background: .white) {
                    TextField("you@example.com", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .onChange(of: email) { _, _ in justSaved = false }
                    emailTag
                }
                if showErrors && !emailError.isEmpty {
                    InlineError(message: emailError)
                }
                Text("Used to log in and reset your password. Changing it requires re-verification.")
                    .font(.system(size: 12))
                    .foregroundColor(HHColor.textFaint)
                    .padding(.horizontal, 4)
                    .padding(.top, 8)

                saveButton
                    .padding(.top, 22)

                if isDirty && !justSaved {
                    SecondaryTextButton(title: "Discard Changes") { loadFromStore() }
                        .padding(.top, 4)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(HHColor.background)
        .navigationBarHidden(true)
        .onAppear {
            if !loaded {
                loadFromStore()
                loaded = true
            }
        }
    }

    // MARK: - Pieces

    private var header: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .bottomTrailing) {
                AvatarView(initial: String(trimmedName.first ?? "?").uppercased(), index: 1, size: 92, photo: photo)
                PhotoPickerButton(onPick: { photo = $0; justSaved = false }) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 13))
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(HHColor.primaryGreen))
                        .overlay(Circle().stroke(HHColor.background, lineWidth: 3))
                }
                .accessibilityLabel(photo == nil ? "Add photo" : "Change photo")
            }
            Text(trimmedName.isEmpty ? "Your name" : trimmedName)
                .font(.system(size: 21, weight: .semibold))
                .foregroundColor(HHColor.textPrimary)
                .padding(.top, 4)
            Text("Member since \(Self.memberFormatter.string(from: store.memberSince))")
                .font(.system(size: 13))
                .foregroundColor(HHColor.textMuted)
            HStack(spacing: 14) {
                PhotoPickerButton(onPick: { photo = $0; justSaved = false }) {
                    Text(photo == nil ? "Add Photo" : "Change Photo")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(HHColor.primaryGreen)
                }
                if photo != nil {
                    Button("Remove") {
                        photo = nil
                        justSaved = false
                    }
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(HHColor.delete)
                }
            }
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
    }

    private var stats: some View {
        HStack(spacing: 8) {
            stat(value: "\(store.splits.count)", label: "Splits")
            stat(value: "\(store.friends.count)", label: "Friends")
            stat(value: Money.format(store.toCollect).replacingOccurrences(of: ".00", with: ""), label: "To collect")
        }
    }

    private func stat(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(HHColor.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(HHColor.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 13)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .hhCardShadow()
    }

    private var emailTag: some View {
        let (text, bg, fg): (String, Color, Color) = !emailError.isEmpty
            ? ("Required", HHColor.errorBg, HHColor.error)
            : emailChanged
                ? ("Unverified", HHColor.activeChipBg, HHColor.activeChipFg)
                : ("Verified", HHColor.pillGreenBg, HHColor.primaryGreen)
        return Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(fg)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(bg)
            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
    }

    private var saveButton: some View {
        let canSave = isDirty && isValid
        let saved = justSaved && !isDirty
        return Button {
            guard isDirty else { return }
            guard isValid else {
                triedToSave = true
                return
            }
            store.updateProfile(name: trimmedName, email: trimmedEmail, photo: photo)
            name = trimmedName
            email = trimmedEmail
            triedToSave = false
            withAnimation(.easeOut(duration: 0.2)) { justSaved = true }
        } label: {
            Text(saved ? "Saved \u{2713}" : "Save Changes")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(canSave ? .white : (saved ? HHColor.primaryGreen : HHColor.disabledFg))
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(canSave ? HHColor.primaryGreen : (saved ? HHColor.pillGreenBg : HHColor.disabledBg))
                .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                .shadow(color: canSave ? HHColor.primaryGreen.opacity(0.26) : .clear, radius: 14, x: 0, y: 10)
        }
        .buttonStyle(HHPressStyle())
    }

    private func loadFromStore() {
        name = store.userName
        email = store.userEmail
        photo = store.profilePhoto
        triedToSave = false
    }
}

#Preview {
    NavigationStack {
        ProfileView()
    }
    .environmentObject(SplitStore())
}
