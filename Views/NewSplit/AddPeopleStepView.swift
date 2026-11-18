import SwiftUI

/// Step 2: who's in the split. In Custom mode, each person's amount can be fixed
/// and everyone else auto-adjusts.
struct AddPeopleStepView: View {
    @Binding var draft: NewSplitDraft
    var onBack: () -> Void
    var onNext: () -> Void

    @State private var showAddPerson = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                FlowHeader(title: draft.mode == .custom ? "Custom Amounts" : "Add People", onBack: onBack)

                StepIndicator(currentStep: 2)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)

                Text("Add members to this split")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                    .padding(.bottom, 9)

                if draft.mode == .custom {
                    CustomAmountsHint(draft: $draft)
                        .padding(.bottom, 10)
                }

                PeopleEditor(draft: $draft, onAddPerson: { showAddPerson = true })

                HStack {
                    Text("Total")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(HHColor.textPrimary)
                    Spacer()
                    Text(Money.format(draft.total))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(HHColor.textPrimary)
                }
                .padding(.horizontal, 4)
                .padding(.top, 18)

                // What everyone is splitting, right under the total.
                HStack(spacing: 6) {
                    Text(draft.icon)
                        .font(.system(size: 14))
                    Text(draft.name.trimmingCharacters(in: .whitespaces).isEmpty
                         ? "Untitled split"
                         : draft.name.trimmingCharacters(in: .whitespaces))
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundColor(HHColor.textSecondary)
                        .lineLimit(1)
                    Spacer()
                    Text(draft.people.count == 1 ? "1 person" : "\(draft.people.count) people")
                        .font(.system(size: 12.5))
                        .foregroundColor(HHColor.textMuted)
                }
                .padding(.horizontal, 4)
                .padding(.top, 4)
                .accessibilityElement(children: .combine)

                if draft.mode == .custom {
                    MatchBanner(draft: draft)
                        .padding(.top, 12)
                } else if !draft.people.isEmpty {
                    Text("\(Money.format(draft.total)) \u{00F7} \(draft.people.count) = \(Money.format(draft.perPerson)) each")
                        .font(.system(size: 12.5))
                        .foregroundColor(HHColor.textMuted)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .padding(.top, 10)
                }

                PrimaryButton(title: "Next", enabled: draft.isPeopleStepValid, action: onNext)
                    .padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .sheet(isPresented: $showAddPerson) {
            AddPersonSheet(draft: $draft)
        }
    }
}

/// Explains custom amounts, with "Split evenly" once someone's amount is fixed.
struct CustomAmountsHint: View {
    @Binding var draft: NewSplitDraft

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle")
                .font(.system(size: 15))
                .foregroundColor(HHColor.primaryGreen)
                .accessibilityHidden(true)
            Text("Type an amount to fix it. Everyone else auto-adjusts to cover the rest.")
                .font(.system(size: 12.5))
                .foregroundColor(HHColor.textBody)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            if draft.hasLocked {
                Button("Split evenly") {
                    withAnimation(.easeOut(duration: 0.2)) { draft.splitEvenly() }
                }
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundColor(HHColor.primaryGreen)
            }
        }
        .padding(12)
        .background(HHColor.pillGreenBgLight)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

#Preview {
    AddPeopleStepView(draft: .constant({
        var d = SplitStore().blankDraft()
        d.name = "Dinner"
        d.totalText = "1200"
        return d
    }()), onBack: {}, onNext: {})
    .environmentObject(SplitStore())
}
