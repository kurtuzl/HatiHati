import SwiftUI

struct SplitDetailsView: View {
    @EnvironmentObject var store: SplitStore
    @Environment(\.dismiss) private var dismiss
    let splitID: SplitItem.ID

    @State private var showDeleteConfirm = false
    @State private var showEdit = false
    @State private var showReceipt = false

    private var split: SplitItem? {
        store.split(id: splitID)
    }

    var body: some View {
        Group {
            if let split {
                ScrollView {
                    VStack(spacing: 12) {
                        ScreenHeader(title: "Split Details")
                        summary(split)
                        trackingCard(split)
                        peopleCard(split)
                        receiptCard(split)
                        if !split.note.isEmpty {
                            noteCard(split)
                        }
                        actionButtons
                            .padding(.top, 6)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 6)
                    .padding(.bottom, 24)
                }
                .background(HHColor.background)
                .alert("Delete this split?", isPresented: $showDeleteConfirm) {
                    Button("Delete Split", role: .destructive) {
                        store.deleteSplit(id: split.id)
                        dismiss()
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("\u{201C}\(split.name)\u{201D} (\(Money.format(split.total))) will be removed from your history. This can\u{2019}t be undone.")
                }
                .fullScreenCover(isPresented: $showReceipt) {
                    ReceiptViewerSheet(data: split.receipt)
                }
            } else {
                Color.clear
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $showEdit) {
            EditSplitView(splitID: splitID)
        }
    }

    // MARK: - Sections

    private func summary(_ split: SplitItem) -> some View {
        VStack(spacing: 8) {
            Text(split.icon).font(.system(size: 46))
            Text(split.name)
                .font(.system(size: 21, weight: .semibold))
                .foregroundColor(HHColor.textPrimary)
                .multilineTextAlignment(.center)
            Text(Money.format(split.total))
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(HHColor.textPrimary)
            Text("\(split.fullDayLabel) \u{00B7} \(split.people.count) \(split.people.count == 1 ? "person" : "people")")
                .font(.system(size: 13))
                .foregroundColor(HHColor.textMuted)
            HStack(spacing: 6) {
                Circle()
                    .fill(split.allPaid ? HHColor.primaryGreen : HHColor.activeChipFg)
                    .frame(width: 7, height: 7)
                Text(split.allPaid ? "Completed" : "In progress")
                    .font(.system(size: 12.5, weight: .semibold))
            }
            .foregroundColor(split.allPaid ? HHColor.primaryGreen : HHColor.activeChipFg)
            .padding(.horizontal, 13)
            .padding(.vertical, 6)
            .background(split.allPaid ? HHColor.pillGreenBg : HHColor.activeChipBg)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 4)
    }

    private func trackingCard(_ split: SplitItem) -> some View {
        let fraction = split.people.isEmpty ? 0 : Double(split.paidCount) / Double(split.people.count)
        let accent = split.allPaid ? HHColor.primaryGreen : HHColor.strengthWeak
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("Payment Tracking")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                Spacer()
                Text("\(split.paidCount) of \(split.people.count) paid")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(split.allPaid ? HHColor.primaryGreen : HHColor.pending)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(hex: "EDEFE9"))
                    Capsule()
                        .fill(accent)
                        .frame(width: geo.size.width * CGFloat(fraction))
                }
            }
            .frame(height: 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: fraction)
            .accessibilityElement()
            .accessibilityLabel("\(Int((fraction * 100).rounded())) percent paid")

            if split.allPaid {
                HStack(spacing: 7) {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Split completed \u{2014} everyone has paid.")
                        .font(.system(size: 12.5, weight: .semibold))
                }
                .foregroundColor(HHColor.primaryGreen)
            } else {
                Text("\(Money.format(split.stillToCollect)) still to collect")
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
                    AvatarView(initial: person.initial, index: index, size: 34,
                               photo: store.photo(for: person.name, isYou: person.isYou))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(person.displayName)
                            .font(.system(size: 15.5, weight: .medium))
                            .foregroundColor(person.paid && !person.isYou ? HHColor.textSecondary : HHColor.textPrimary)
                        Text(person.isYou ? "Host \u{00B7} Paid the bill" : (person.paid ? "Paid" : "Pending"))
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(person.paid ? HHColor.primaryGreen : HHColor.pending)
                    }
                    Spacer()
                    Text(Money.format(person.amount))
                        .font(.system(size: 15.5, weight: .semibold))
                        .foregroundColor(person.paid && !person.isYou ? HHColor.textMuted : HHColor.textPrimary)
                    if person.isYou {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 12))
                            .foregroundColor(HHColor.primaryGreen)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(HHColor.pillGreenBg))
                            .accessibilityLabel("Host")
                    } else {
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                store.togglePaid(splitID: split.id, personID: person.id)
                            }
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(person.paid ? HHColor.primaryGreen : Color.clear)
                                    .overlay(Circle().stroke(person.paid ? HHColor.primaryGreen : Color(hex: "D6DAD3"), lineWidth: 1.8))
                                    .frame(width: 32, height: 32)
                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(person.paid ? .white : Color(hex: "CBD1C9"))
                            }
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(person.paid ? "Mark \(person.name) as not paid" : "Mark \(person.name) as paid")
                    }
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 11)
                if index < split.people.count - 1 {
                    Rectangle().fill(HHColor.divider).frame(height: 1).padding(.leading, 56)
                }
            }
        }
        .padding(6)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .hhCardShadow()
    }

    @ViewBuilder
    private func receiptCard(_ split: SplitItem) -> some View {
        if let image = Image(photoData: split.receipt) {
            Button { showReceipt = true } label: {
                VStack(spacing: 0) {
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(height: 140)
                        .frame(maxWidth: .infinity)
                        .clipped()
                    HStack {
                        Label("Receipt", systemImage: "doc.text.image")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(HHColor.textPrimary)
                        Spacer()
                        Text("View full")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(HHColor.primaryGreen)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .hhCardShadow()
            }
            .buttonStyle(.plain)
            .accessibilityLabel("View receipt")
        } else {
            PhotoPickerButton(onPick: { store.setReceipt($0, for: split.id) }) {
                HStack(spacing: 8) {
                    Image(systemName: "camera")
                    Text("Attach Receipt Photo")
                        .font(.system(size: 14.5, weight: .semibold))
                }
                .foregroundColor(HHColor.primaryGreen)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(HHColor.primaryGreen.opacity(0.4), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                )
                .contentShape(Rectangle())
            }
        }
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

    private var actionButtons: some View {
        HStack(spacing: 10) {
            Button { showEdit = true } label: {
                HStack(spacing: 7) {
                    Image(systemName: "pencil")
                    Text("Edit")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(HHColor.primaryGreen)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(HHColor.pillGreenBg)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(HHPressStyle())

            Button { showDeleteConfirm = true } label: {
                HStack(spacing: 7) {
                    Image(systemName: "trash")
                    Text("Delete")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(HHColor.delete)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(HHColor.errorBg)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(HHPressStyle())
        }
    }
}

#Preview {
    let store = SplitStore()
    return NavigationStack {
        SplitDetailsView(splitID: store.splits.first!.id)
    }
    .environmentObject(store)
}
