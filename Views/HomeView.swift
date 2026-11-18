import SwiftUI

/// Screens pushed from Home besides split details. Everything on Home's stack
/// is pushed by value, so a split opened from Notifications lands on top
/// instead of being slipped in underneath it.
enum HomeRoute: Hashable {
    case notifications
}

struct HomeView: View {
    @EnvironmentObject var store: SplitStore
    var goToNewSplit: () -> Void
    var goToHistory: () -> Void
    var goToSettings: () -> Void = {}

    /// Height of the Recent Splits list when it scrolls: three full rows
    /// plus the top of a fourth, so New Split stays visible without scrolling.
    private let recentListHeight: CGFloat = 238
    @State private var topVisibleID: SplitItem.ID?

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning,"
        case 12..<18: return "Good afternoon,"
        default: return "Good evening,"
        }
    }

    private static let monthLabelFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM yyyy"
        return f
    }()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header

                monthCard
                    .padding(.top, 16)

                HStack(alignment: .firstTextBaseline) {
                    HStack(spacing: 8) {
                        Text("Recent Splits")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(HHColor.textPrimary)
                        if store.activeSplitCount > 0 {
                            Text("\(store.activeSplitCount) active")
                                .font(.system(size: 11.5, weight: .semibold))
                                .foregroundColor(HHColor.activeChipFg)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(HHColor.activeChipBg)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                    }
                    Spacer()
                    Button("See All", action: goToHistory)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(HHColor.primaryGreen)
                }
                .padding(.horizontal, 2)
                .padding(.top, 20)
                .padding(.bottom, 10)

                if store.splits.isEmpty {
                    emptyState
                } else {
                    recentList
                }

                Button(action: goToNewSplit) {
                    HStack(spacing: 9) {
                        Image(systemName: "plus")
                            .font(.system(size: 15, weight: .bold))
                        Text("New Split")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(HHColor.primaryGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                    .hhPrimaryShadow()
                }
                .buttonStyle(HHPressStyle())
                .padding(.top, 16)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .background(HHColor.background)
        .navigationBarHidden(true)
        .navigationDestination(for: SplitItem.ID.self) { id in
            SplitDetailsView(splitID: id)
        }
        .navigationDestination(for: HomeRoute.self) { route in
            switch route {
            case .notifications:
                NotificationsView(goToSettings: goToSettings)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting)
                    .font(.system(size: 15))
                    .foregroundColor(HHColor.textSecondary)
                Text("\(store.userName)!")
                    .font(.system(size: 28, weight: .bold))
                    .tracking(-0.5)
                    .foregroundColor(HHColor.textPrimary)
                Text("Ready to split today?")
                    .font(.system(size: 14))
                    .foregroundColor(HHColor.textMuted)
                    .padding(.top, 4)
            }
            Spacer()
            NavigationLink(value: HomeRoute.notifications) {
                ZStack(alignment: .topTrailing) {
                    Circle().fill(Color.white).frame(width: 40, height: 40)
                        .hhCardShadow()
                        .overlay(
                            Image(systemName: "bell")
                                .foregroundColor(HHColor.primaryGreen)
                        )
                    if store.hasUnreadNotifications {
                        Circle()
                            .fill(HHColor.delete)
                            .frame(width: 10, height: 10)
                            .overlay(Circle().stroke(Color.white, lineWidth: 1.6))
                            .offset(x: -8, y: 8)
                    }
                }
                .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(store.hasUnreadNotifications ? "Notifications, unread" : "Notifications")
        }
    }

    private var monthCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Your Share This Month")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.82))
                Spacer()
                Text(Self.monthLabelFormatter.string(from: Date()))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.62))
            }

            Text(Money.format(store.yourShareThisMonth))
                .font(.system(size: 34, weight: .bold))
                .tracking(-0.8)
                .foregroundColor(.white)
                .padding(.top, 9)

            Text("of \(Money.format(store.thisMonthTotal)) in bills across \(store.thisMonthSplitCount) \(store.thisMonthSplitCount == 1 ? "split" : "splits")")
                .font(.system(size: 12.5, weight: .medium))
                .foregroundColor(HHColor.mintText)
                .padding(.top, 6)

            HStack(spacing: 8) {
                Button {
                    store.historyStatus = .pending
                    store.historySort = .newest
                    goToHistory()
                } label: {
                    statTile(title: "To collect", value: store.toCollect)
                }
                .buttonStyle(.plain)
                statTile(title: "Collected", value: store.collected)
            }
            .padding(.top, 16)
        }
        .padding(.horizontal, 22)
        .padding(.top, 20)
        .padding(.bottom, 18)
        .background(HHColor.primaryGreen)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: HHColor.primaryGreen.opacity(0.26), radius: 20, x: 0, y: 12)
    }

    private func statTile(title: String, value: Double) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundColor(.white.opacity(0.72))
            Text(Money.format(value))
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .background(Color.white.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
    }

    // MARK: - Recent list (scrolls inside its card after 3 rows)

    private var recentList: some View {
        let list = store.homeRecentSplits
        return Group {
            if list.count > 3 {
                scrollingRecentList(list)
            } else {
                recentRows(list)
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .hhCardShadow()
    }

    private func recentRows(_ list: [SplitItem]) -> some View {
        VStack(spacing: 0) {
            ForEach(list) { split in
                NavigationLink(value: split.id) {
                    SplitRow(split: split)
                }
                .buttonStyle(.plain)
                .id(split.id)
            }
        }
        .scrollTargetLayout()
        .padding(.horizontal, 6)
        .padding(.top, 6)
        .padding(.bottom, 10)
    }

    private func scrollingRecentList(_ list: [SplitItem]) -> some View {
        let topIndex = list.firstIndex { $0.id == topVisibleID } ?? 0
        let showMoreHint = topIndex < list.count - 3

        return ScrollView(.vertical, showsIndicators: false) {
            recentRows(list)
        }
        .scrollPosition(id: $topVisibleID)
        .frame(height: recentListHeight)
        .overlay(alignment: .bottom) {
            if showMoreHint {
                ZStack(alignment: .bottom) {
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(0), location: 0),
                            .init(color: .white, location: 0.62)
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                    .frame(height: 64)
                    .allowsHitTesting(false)

                    Button {
                        let next = min(topIndex + 2, list.count - 1)
                        withAnimation(.easeInOut(duration: 0.35)) {
                            topVisibleID = list[next].id
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Text("Scroll for \(list.count - 3) more")
                                .font(.system(size: 12.5, weight: .semibold))
                            Image(systemName: "chevron.down")
                                .font(.system(size: 10, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 7)
                        .background(HHColor.primaryGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .shadow(color: HHColor.primaryGreen.opacity(0.28), radius: 7, x: 0, y: 6)
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 10)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: showMoreHint)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(HHColor.pillGreenBgLight)
                    .frame(width: 64, height: 64)
                Image(systemName: "receipt")
                    .font(.system(size: 26))
                    .foregroundColor(HHColor.primaryGreen)
            }
            Text("No splits yet")
                .font(.system(size: 16.5, weight: .semibold))
                .foregroundColor(HHColor.textPrimary)
            Text("Start your first split and let Hati-Hati do the math for you.")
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
    }
}

#Preview {
    NavigationStack {
        HomeView(goToNewSplit: {}, goToHistory: {}, goToSettings: {})
    }
    .environmentObject(SplitStore())
}
