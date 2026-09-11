import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: SplitStore
    var goToNewSplit: () -> Void
    var goToHistory: () -> Void

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning,"
        case 12..<18: return "Good afternoon,"
        default: return "Good evening,"
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header

                monthCard
                    .padding(.top, 20)

                HStack(alignment: .firstTextBaseline) {
                    Text("Recent Splits")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(HHColor.textPrimary)
                    Spacer()
                    Button("See All", action: goToHistory)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(HHColor.primaryGreen)
                }
                .padding(.top, 26)
                .padding(.bottom, 11)

                if store.recentSplits.isEmpty {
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
                .padding(.top, 22)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(HHColor.background)
        .navigationBarHidden(true)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting)
                    .font(.system(size: 15))
                    .foregroundColor(HHColor.textSecondary)
                Text(store.userName)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(HHColor.textPrimary)
                Text("Ready to split today?")
                    .font(.system(size: 14))
                    .foregroundColor(HHColor.textMuted)
                    .padding(.top, 4)
            }
            Spacer()
            ZStack {
                Circle().fill(Color.white).frame(width: 40, height: 40)
                    .hhCardShadow()
                Image(systemName: "bell")
                    .foregroundColor(HHColor.primaryGreen)
            }
        }
    }

    private var monthCard: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 9) {
                Text("Total Split This Month")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.82))
                Text(Money.format(store.thisMonthTotal))
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.white)
            }
            Spacer()
            HStack(alignment: .bottom, spacing: 5) {
                bar(22, 0.35)
                bar(34, 0.5)
                bar(28, 0.4)
                bar(46, 1.0)
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 20)
        .background(HHColor.primaryGreen)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: HHColor.primaryGreen.opacity(0.26), radius: 20, x: 0, y: 12)
    }

    private func bar(_ height: CGFloat, _ opacity: Double) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(Color.white.opacity(opacity))
            .frame(width: 9, height: height)
    }

    private var recentList: some View {
        VStack(spacing: 0) {
            ForEach(Array(store.recentSplits.prefix(4).enumerated()), id: \.element.id) { index, split in
                NavigationLink(value: split.id) {
                    SplitRow(split: split)
                }
                .buttonStyle(.plain)
                if index < min(store.recentSplits.count, 4) - 1 {
                    Divider().padding(.leading, 14)
                }
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .hhCardShadow()
        .navigationDestination(for: SplitItem.ID.self) { id in
            SplitDetailsView(splitID: id)
        }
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
        HomeView(goToNewSplit: {}, goToHistory: {})
    }
    .environmentObject(SplitStore())
}
