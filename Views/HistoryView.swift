import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var store: SplitStore
    @State private var query: String = ""
    @State private var showFilter = false

    private var sections: [(title: String, items: [SplitItem])] {
        store.historySections(query: query)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("History")
                    .font(.system(size: 30, weight: .bold))
                    .tracking(-0.6)
                    .foregroundColor(HHColor.textPrimary)
                    .padding(.bottom, 14)

                HStack(spacing: 9) {
                    searchBar
                    filterButton
                }
                .padding(.bottom, store.historyFilterActive ? 12 : 20)

                if store.historyFilterActive {
                    HStack(spacing: 6) {
                        ForEach(store.historyFilterChips, id: \.self) { chip in
                            Text(chip)
                                .font(.system(size: 12.5, weight: .semibold))
                                .foregroundColor(HHColor.primaryGreen)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(HHColor.pillGreenBg)
                                .clipShape(Capsule())
                        }
                        Button("Clear") {
                            withAnimation(.easeOut(duration: 0.2)) {
                                store.historyStatus = .all
                                store.historySort = .newest
                            }
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(HHColor.textSecondary)
                        .padding(.leading, 4)
                        Spacer()
                    }
                    .padding(.bottom, 18)
                    .transition(.opacity)
                }

                if sections.isEmpty {
                    noResults
                } else {
                    ForEach(sections, id: \.title) { section in
                        VStack(alignment: .leading, spacing: 9) {
                            Text(section.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(HHColor.textSecondary)

                            VStack(spacing: 0) {
                                ForEach(section.items) { split in
                                    NavigationLink(value: split.id) {
                                        SplitRow(split: split)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(6)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .hhCardShadow()
                        }
                        .padding(.bottom, 22)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(HHColor.background)
        .navigationBarHidden(true)
        .navigationDestination(for: SplitItem.ID.self) { id in
            SplitDetailsView(splitID: id)
        }
        .sheet(isPresented: $showFilter) {
            HistoryFilterSheet()
        }
    }

    private var searchBar: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(HHColor.textFaint)
                .accessibilityHidden(true)
            TextField("Search splits\u{2026}", text: $query)
                .font(.system(size: 15, weight: .medium))
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(HHColor.textFaint)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 13)
        .frame(height: 44)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .hhCardShadow()
    }

    private var filterButton: some View {
        let active = store.historyFilterActive
        return Button { showFilter = true } label: {
            Image(systemName: "line.3.horizontal.decrease")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(active ? .white : HHColor.primaryGreen)
                .frame(width: 44, height: 44)
                .background(active ? HHColor.primaryGreen : Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                .hhCardShadow()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(active ? "Filter and sort, filters on" : "Filter and sort")
    }

    private var noResults: some View {
        VStack(spacing: 6) {
            Text("No splits found")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(HHColor.textPrimary)
            Text("Try a different name or clear the search.")
                .font(.system(size: 13.5))
                .foregroundColor(HHColor.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .padding(.horizontal, 24)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .hhCardShadow()
    }
}

#Preview {
    NavigationStack {
        HistoryView()
    }
    .environmentObject(SplitStore())
}
