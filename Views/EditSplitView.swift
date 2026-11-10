import SwiftUI

/// Edit Split: change the name, icon, total, Equal/Custom, members, note, date
/// and receipt of a saved split. Paid ticks are kept for people who stay.
struct EditSplitView: View {
    @EnvironmentObject var store: SplitStore
    @Environment(\.dismiss) private var dismiss
    let splitID: SplitItem.ID

    @State private var draft = NewSplitDraft()
    @State private var loaded = false
    @State private var showIconPicker = false
    @State private var showAddPerson = false
    @State private var showDatePicker = false
    @State private var showReceipt = false

    private var canSave: Bool {
        draft.isDetailsStepValid && draft.isPeopleStepValid
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(title: "Edit Split")

                label("Split Name", top: 10)
                SplitNameField(draft: $draft, showIconPicker: $showIconPicker)

                label("Total Amount")
                TotalAmountField(draft: $draft)

                label("Split Type")
                SplitTypePicker(mode: draft.mode) { draft.setMode($0) }

                label("Members")
                if draft.mode == .custom {
                    CustomAmountsHint(draft: $draft)
                        .padding(.bottom, 10)
                }
                PeopleEditor(draft: $draft, showEqualAmounts: true, onAddPerson: { showAddPerson = true })

                VStack(alignment: .leading, spacing: 4) {
                    Text("Note")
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
                .padding(.top, 16)

                DateRow(date: draft.date) { showDatePicker = true }
                    .padding(.top, 10)

                ReceiptPickerCard(receipt: $draft.receipt) { showReceipt = true }
                    .padding(.top, 10)

                if draft.mode == .custom {
                    MatchBanner(draft: draft)
                        .padding(.top, 14)
                }

                PrimaryButton(title: "Save Changes", enabled: canSave) {
                    store.updateSplit(id: splitID, from: draft)
                    dismiss()
                }
                .padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(HHColor.background)
        .navigationBarHidden(true)
        .onAppear {
            guard !loaded, let split = store.split(id: splitID) else { return }
            draft = store.draft(from: split)
            loaded = true
        }
        .sheet(isPresented: $showIconPicker) {
            IconPickerSheet(selected: Binding(
                get: { draft.icon },
                set: { draft.icon = $0; draft.iconPicked = true }
            ))
        }
        .sheet(isPresented: $showAddPerson) {
            AddPersonSheet(draft: $draft)
        }
        .sheet(isPresented: $showDatePicker) {
            DatePickerSheet(date: $draft.date)
        }
        .fullScreenCover(isPresented: $showReceipt) {
            ReceiptViewerSheet(data: draft.receipt)
        }
    }

    private func label(_ text: String, top: CGFloat = 18) -> some View {
        Text(text)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(HHColor.textPrimary)
            .padding(.top, top)
            .padding(.bottom, 8)
    }
}

#Preview {
    let store = SplitStore()
    return NavigationStack {
        EditSplitView(splitID: store.splits.first!.id)
    }
    .environmentObject(store)
}
