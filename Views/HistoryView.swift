import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var store: SplitStore
    @State private var query: String = ""

    private var sections: [(month: String, items: [SplitItem])] {
        store.splits(matching: query)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("History")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(HHColor.textPrimary)
                    .padding(.bottom, 14)

                searchBar
                    .padding(.bottom, 20)

                if sections.isEmpty {
                    noResults
                } else {
                    ForEach(sections, id: \.month) { section in
                        VStack(alignment: .leading, spacing: 9) {
                            Text(section.month)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(HHColor.textSecondary)

                            VStack(spacing: 0) {
                                ForEach(Array(section.items.enumerated()), id: \.element.id) { index, split in
                                    NavigationLink(value: split.id) {
                                        SplitRow(split: split)
                                    }
                                    .buttonStyle(.plain)
                                    if index < section.items.count - 1 {
                                        Divider().padding(.leading, 14)
                                    }
                                }
                            }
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
        .background(HHColor.background)
        .navigationBarHidden(true)
        .navigationDestination(for: SplitItem.ID.self) { id in
            SplitDetailsView(splitID: id)
        }
    }

    private var searchBar: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(HHColor.textFaint)
            TextField("Search splits\u{2026}", text: $query)
                .font(.system(size: 15, weight: .medium))
        }
        .padding(.horizontal, 13)
        .frame(height: 44)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .hhCardShadow()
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
