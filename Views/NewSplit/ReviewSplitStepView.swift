import SwiftUI

/// Step 3: check everything, pick the date, add a note or receipt, then save.
struct ReviewSplitStepView: View {
    @EnvironmentObject var store: SplitStore
    @Binding var draft: NewSplitDraft
    @Binding var showIconPicker: Bool
    var onBack: () -> Void
    var onSave: () -> Void

    @State private var showDatePicker = false
    @State private var showReceipt = false

    private var metaText: String {
        let count = draft.people.count
        let people = "\(count) \(count == 1 ? "person" : "people")"
        return draft.mode == .equal
            ? "\(Money.format(draft.perPerson)) each \u{00B7} \(people)"
            : "Custom amounts \u{00B7} \(people)"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                FlowHeader(title: "Review Split", onBack: onBack)

                StepIndicator(currentStep: 3)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)

                VStack(spacing: 5) {
                    Button(action: { showIconPicker = true }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .fill(Color.white)
                                .frame(width: 74, height: 74)
                                .hhCardShadow()
                            Text(draft.icon).font(.system(size: 38))
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Change icon")
                    Text(draft.name.isEmpty ? "Untitled Split" : draft.name)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(HHColor.textPrimary)
                        .padding(.top, 6)
                    Text(Money.format(draft.total))
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(HHColor.textPrimary)
                    Text(metaText)
                        .font(.system(size: 12.5))
                        .foregroundColor(HHColor.textMuted)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 16)

                VStack(spacing: 0) {
                    ForEach(Array(draft.people.enumerated()), id: \.element.id) { index, person in
                        HStack(spacing: 12) {
                            AvatarView(initial: person.initial, index: index, size: 32,
                                       photo: store.photo(for: person.name, isYou: person.isYou))
                            Text(person.displayName)
                                .font(.system(size: 15.5, weight: .medium))
                                .foregroundColor(HHColor.textPrimary)
                            Spacer()
                            Text(Money.format(draft.amount(for: person)))
                                .font(.system(size: 15.5, weight: .semibold))
                                .foregroundColor(HHColor.textPrimary)
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 11)
                    }
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .hhCardShadow()

                DateRow(date: draft.date) { showDatePicker = true }
                    .padding(.top, 12)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Note (Optional)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(HHColor.textMuted)
                    TextField("Add a note\u{2026}", text: $draft.note)
                        .font(.system(size: 15, weight: .medium))
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 13)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .hhCardShadow()
                .padding(.top, 10)

                ReceiptPickerCard(receipt: $draft.receipt) { showReceipt = true }
                    .padding(.top, 10)

                PrimaryButton(title: "Save Split", action: onSave)
                    .padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .sheet(isPresented: $showDatePicker) {
            DatePickerSheet(date: $draft.date)
        }
        .fullScreenCover(isPresented: $showReceipt) {
            ReceiptViewerSheet(data: draft.receipt)
        }
    }
}

/// Calendar icon + "Date" + the chosen date (Review and Edit Split).
struct DateRow: View {
    let date: Date
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 11) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(HHColor.pillGreenBgLight)
                    .frame(width: 30, height: 30)
                    .overlay(
                        Image(systemName: "calendar")
                            .font(.system(size: 14))
                            .foregroundColor(HHColor.primaryGreen)
                    )
                Text("Date")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(HHColor.textPrimary)
                Spacer()
                Text(SplitItem.fullDayFormatter.string(from: date))
                    .font(.system(size: 14.5))
                    .foregroundColor(HHColor.textMuted)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(HHColor.textFaint)
            }
            .padding(.horizontal, 15)
            .frame(height: 58)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .hhCardShadow()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ReviewSplitStepView(draft: .constant({
        var d = SplitStore().blankDraft()
        d.name = "Dinner"
        d.totalText = "1200"
        return d
    }()), showIconPicker: .constant(false), onBack: {}, onSave: {})
    .environmentObject(SplitStore())
}
