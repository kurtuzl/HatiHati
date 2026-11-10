import SwiftUI

/// "Add Person" sheet: type a name, or tap a saved friend to add them.
/// New names are saved to your friends list.
struct AddPersonSheet: View {
    @EnvironmentObject var store: SplitStore
    @Binding var draft: NewSplitDraft
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @FocusState private var focused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }

    /// Saved friends who aren't in this split yet.
    private var friendPicks: [String] {
        let inSplit = Set(draft.people.map { $0.name.lowercased() })
        return store.friends.filter { !inSplit.contains($0.lowercased()) }
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetGrabber()
            SheetTitle(title: "Add Person", subtitle: "Who else is in on this bill?")

            TextField("Name", text: $name)
                .font(.system(size: 16, weight: .medium))
                .textInputAutocapitalization(.words)
                .focused($focused)
                .submitLabel(.done)
                .onSubmit(add)
                .padding(.horizontal, 15)
                .frame(height: 52)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .hhCardShadow()
                .padding(.top, 18)

            if !friendPicks.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("SAVED FRIENDS \u{00B7} TAP TO ADD")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(0.6)
                        .foregroundColor(HHColor.textMuted)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(friendPicks.enumerated()), id: \.element) { index, friend in
                                Button {
                                    withAnimation(.easeOut(duration: 0.2)) { draft.addPerson(named: friend) }
                                } label: {
                                    HStack(spacing: 7) {
                                        AvatarView(initial: String(friend.prefix(1)).uppercased(), index: index + 1, size: 24,
                                                   photo: store.photo(for: friend, isYou: false))
                                        Text(friend)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(HHColor.textPrimary)
                                    }
                                    .padding(.leading, 5)
                                    .padding(.trailing, 12)
                                    .frame(height: 36)
                                    .background(Color.white)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(HHColor.outlineBorder, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Add \(friend)")
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 16)
            }

            Text("New names are saved to your friends list.")
                .font(.system(size: 12))
                .foregroundColor(HHColor.textFaint)
                .padding(.top, 12)

            PrimaryButton(title: "Add to Split", enabled: !trimmed.isEmpty, height: 52, action: add)
                .padding(.top, 14)

            SecondaryTextButton(title: "Cancel") { dismiss() }
                .padding(.top, 4)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .onAppear { focused = true }
        .hhSheet([.medium])
    }

    private func add() {
        guard !trimmed.isEmpty else { return }
        draft.addPerson(named: trimmed)
        store.rememberFriend(trimmed)
        dismiss()
    }
}

#Preview {
    Text("Preview").sheet(isPresented: .constant(true)) {
        AddPersonSheet(draft: .constant(SplitStore().blankDraft()))
            .environmentObject(SplitStore())
    }
}
