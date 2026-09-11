import SwiftUI

struct SplitDetailsView: View {
    @EnvironmentObject var store: SplitStore
    @Environment(\.dismiss) private var dismiss
    let splitID: SplitItem.ID
    @State private var showDeleteConfirm = false

    private var split: SplitItem? {
        store.splits.first { $0.id == splitID }
    }

    var body: some View {
        if let split {
            ScrollView {
                VStack(spacing: 12) {
                    header(split)

                    progressCard(split)

                    peopleCard(split)

                    if !split.note.isEmpty {
                        noteCard(split)
                    }

                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "trash")
                            Text("Delete Split")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(HHColor.delete)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .padding(.top, 10)
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)
                .padding(.bottom, 24)
            }
            .background(HHColor.background)
            .navigationBarHidden(true)
            .confirmationDialog(
                "Delete this split?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete Split", role: .destructive) {
                    store.deleteSplit(id: split.id)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will remove \u{201C}\(split.name)\u{201D} and its split details. This can\u{2019}t be undone.")
            }
        } else {
            EmptyView()
        }
    }

    private func header(_ split: SplitItem) -> some View {
        VStack(spacing: 16) {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(HHColor.primaryGreen)
                        .frame(width: 34, height: 34)
                }
                Spacer()
                Text("Split Details")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                Spacer()
                Color.clear.frame(width: 34, height: 34)
            }

            VStack(spacing: 8) {
                Text(split.icon).font(.system(size: 46))
                Text(split.name)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                Text(Money.format(split.total))
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(HHColor.textPrimary)
                Text(split.dayLabel)
                    .font(.system(size: 13))
                    .foregroundColor(HHColor.textMuted)
                statusPill(split)
            }
        }
    }

    private func statusPill(_ split: SplitItem) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(split.allPaid ? HHColor.primaryGreen : HHColor.pending)
                .frame(width: 7, height: 7)
            Text(split.allPaid ? "Completed" : "\(split.paidCount)/\(split.people.count) paid")
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundColor(split.allPaid ? HHColor.primaryGreen : HHColor.pending)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 6)
        .background(split.allPaid ? HHColor.pillGreenBg : HHColor.pending.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func progressCard(_ split: SplitItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("Who's paid")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                Spacer()
                Text("\(split.paidCount)/\(split.people.count)")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(split.allPaid ? HHColor.primaryGreen : HHColor.pending)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(hex: "EDEFE9"))
                    Capsule()
                        .fill(split.allPaid ? HHColor.primaryGreen : HHColor.pending)
                        .frame(width: geo.size.width * CGFloat(split.people.isEmpty ? 0 : Double(split.paidCount) / Double(split.people.count)))
                }
            }
            .frame(height: 8)

            if split.allPaid {
                HStack(spacing: 7) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(HHColor.primaryGreen)
                    Text("Split completed \u{2014} everyone has paid.")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(HHColor.primaryGreen)
                }
            } else {
                let names = split.people.filter { !$0.paid }.map { $0.isYou ? "You" : $0.name }
                Text("Waiting on \(names.joined(separator: ", "))")
                    .font(.system(size: 12.5))
                    .foregroundColor(HHColor.textMuted)
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .hhCardShadow()
    }

    private func peopleCard(_ split: SplitItem) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(split.people.enumerated()), id: \.element.id) { index, person in
                HStack(spacing: 11) {
                    AvatarView(initial: person.initial, index: index, size: 32)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(person.displayName)
                            .font(.system(size: 15.5, weight: .medium))
                            .foregroundColor(HHColor.textPrimary)
                        Text(person.paid ? "Paid" : "Pending")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(person.paid ? HHColor.primaryGreen : HHColor.pending)
                    }
                    Spacer()
                    Text(Money.format(person.amount))
                        .font(.system(size: 15.5, weight: .semibold))
                        .foregroundColor(HHColor.textPrimary)
                    Button {
                        store.togglePaid(splitID: split.id, personID: person.id)
                    } label: {
                        ZStack {
                            Circle()
                                .fill(person.paid ? HHColor.primaryGreen : Color.clear)
                                .overlay(Circle().stroke(person.paid ? HHColor.primaryGreen : Color(hex: "DCDACE"), lineWidth: 1.8))
                                .frame(width: 32, height: 32)
                            if person.paid {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                }
                .padding(.vertical, 9)
                .padding(.horizontal, 11)
                if index < split.people.count - 1 {
                    Divider().padding(.leading, 11)
                }
            }
        }
        .padding(6)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .hhCardShadow()
    }

    private func noteCard(_ split: SplitItem) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Note")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(HHColor.textMuted)
            Text(split.note)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(HHColor.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(13)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .hhCardShadow()
    }
}

#Preview {
    let store = SplitStore()
    return NavigationStack {
        SplitDetailsView(splitID: store.splits.first!.id)
    }
    .environmentObject(store)
}
