import SwiftUI

/// Saved Friends: people you split with often. Tap an avatar to add a photo.
struct SavedFriendsView: View {
    @EnvironmentObject var store: SplitStore
    @State private var newFriend = ""
    @State private var errorMessage: String?

    private var canAdd: Bool {
        !newFriend.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(title: "Saved Friends")

                Text("People you split with often. Tap an avatar to add a photo.")
                    .font(.system(size: 14))
                    .foregroundColor(HHColor.textMuted)
                    .padding(.horizontal, 4)
                    .padding(.top, 6)
                    .padding(.bottom, 14)

                HStack(spacing: 9) {
                    TextField("Add a friend\u{2019}s name", text: $newFriend)
                        .font(.system(size: 15.5, weight: .medium))
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .onSubmit(add)
                        .onChange(of: newFriend) { _, _ in errorMessage = nil }
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                        .hhCardShadow()
                    Button(action: add) {
                        Text("Add")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(canAdd ? .white : HHColor.disabledFg)
                            .padding(.horizontal, 18)
                            .frame(height: 48)
                            .background(canAdd ? HHColor.primaryGreen : HHColor.disabledBg)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(!canAdd)
                }

                if let errorMessage {
                    InlineError(message: errorMessage)
                }

                if store.friends.isEmpty {
                    VStack(spacing: 6) {
                        Text("No saved friends yet")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(HHColor.textPrimary)
                        Text("Anyone you add to a split will show up here.")
                            .font(.system(size: 13.5))
                            .foregroundColor(HHColor.textMuted)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 34)
                    .padding(.horizontal, 24)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .hhCardShadow()
                    .padding(.top, 16)
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(store.friends.enumerated()), id: \.element) { index, friend in
                            friendRow(friend, index: index)
                        }
                    }
                    .padding(5)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .hhCardShadow()
                    .padding(.top, 16)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(HHColor.background)
        .navigationBarHidden(true)
    }

    private func friendRow(_ friend: String, index: Int) -> some View {
        let photo = store.photo(for: friend, isYou: false)
        let count = store.splitCount(for: friend)
        return HStack(spacing: 14) {
            PhotoPickerButton(onPick: { store.setFriendPhoto($0, for: friend) }) {
                ZStack(alignment: .bottomTrailing) {
                    AvatarView(initial: String(friend.prefix(1)).uppercased(), index: index + 1, size: 54, photo: photo)
                    Image(systemName: "camera.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.white)
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(HHColor.primaryGreen))
                        .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
                        .offset(x: 3, y: 3)
                }
            }
            .accessibilityLabel("Add a photo for \(friend)")

            VStack(alignment: .leading, spacing: 3) {
                Text(friend)
                    .font(.system(size: 16.5, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                Text(count == 0 ? "No splits yet" : "In \(count) \(count == 1 ? "split" : "splits")")
                    .font(.system(size: 13))
                    .foregroundColor(HHColor.textMuted)
            }
            Spacer()
            if photo != nil {
                Button("Remove photo") { store.setFriendPhoto(nil, for: friend) }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(HHColor.textMuted)
            }
            Button {
                withAnimation(.easeOut(duration: 0.2)) { store.removeFriend(friend) }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(HHColor.textMuted)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Color(hex: "F4F5F1")))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove \(friend)")
        }
        .padding(12)
    }

    private func add() {
        if let problem = store.addFriend(newFriend) {
            errorMessage = problem
        } else if canAdd {
            newFriend = ""
        }
    }
}

#Preview {
    NavigationStack {
        SavedFriendsView()
    }
    .environmentObject(SplitStore())
}
