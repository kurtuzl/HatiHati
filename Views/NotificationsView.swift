import SwiftUI

/// Bell screen from Home: reminders about splits that still have unpaid shares.
struct NotificationsView: View {
    @EnvironmentObject var store: SplitStore
    var goToSettings: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ScreenHeader(title: "Notifications") {
                    Button("Mark read") {
                        withAnimation(.easeOut(duration: 0.2)) { store.notificationsRead = true }
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(HHColor.primaryGreen)
                    .disabled(store.notificationsRead)
                    .opacity(store.notificationsRead ? 0.5 : 1)
                }

                let items = store.notifications
                if items.isEmpty {
                    VStack(spacing: 10) {
                        Circle()
                            .fill(HHColor.pillGreenBgLight)
                            .frame(width: 64, height: 64)
                            .overlay(
                                Image(systemName: "bell")
                                    .font(.system(size: 26))
                                    .foregroundColor(HHColor.primaryGreen)
                            )
                            .accessibilityHidden(true)
                        Text("You\u{2019}re all caught up")
                            .font(.system(size: 16.5, weight: .semibold))
                            .foregroundColor(HHColor.textPrimary)
                        Text("Reminders about unpaid splits will show up here.")
                            .font(.system(size: 13.5))
                            .foregroundColor(HHColor.textMuted)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 38)
                    .padding(.horizontal, 24)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .hhCardShadow()
                    .padding(.top, 12)
                } else {
                    VStack(spacing: 0) {
                        ForEach(items) { item in
                            NavigationLink(value: item.id) {
                                row(item)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(6)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .hhCardShadow()
                    .padding(.top, 12)
                }

                Button(action: goToSettings) {
                    Text("Notification Settings")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(HHColor.primaryGreen)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(HHColor.pillGreenBg)
                        .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                }
                .buttonStyle(HHPressStyle())
                .padding(.top, 18)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .background(HHColor.background)
        .navigationBarHidden(true)
    }

    private func row(_ item: SplitNotification) -> some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(HHColor.pillGreenBgLight)
                .frame(width: 42, height: 42)
                .overlay(Text(item.icon).font(.system(size: 20)))
            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.system(size: 14.5, weight: item.unread ? .semibold : .medium))
                    .foregroundColor(HHColor.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(item.body)
                    .font(.system(size: 12.5))
                    .foregroundColor(HHColor.textSecondary)
                Text(item.when)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(HHColor.textFaint)
            }
            Spacer(minLength: 0)
            if item.unread {
                Circle()
                    .fill(HHColor.primaryGreen)
                    .frame(width: 8, height: 8)
                    .padding(.top, 6)
                    .accessibilityLabel("Unread")
            }
        }
        .padding(12)
        .background(item.unread ? Color(hex: "F7FAF7") : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .contentShape(Rectangle())
    }
}

#Preview {
    NavigationStack {
        NotificationsView(goToSettings: {})
    }
    .environmentObject(SplitStore())
}
