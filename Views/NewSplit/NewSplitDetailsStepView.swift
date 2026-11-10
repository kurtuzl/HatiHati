import SwiftUI

/// Step 1: what it is, the total, Equal or Custom, and how many people.
struct NewSplitDetailsStepView: View {
    @Binding var draft: NewSplitDraft
    @Binding var showIconPicker: Bool
    var onBack: () -> Void
    var onNext: () -> Void

    private var totalIsInvalid: Bool { !draft.totalText.isEmpty && draft.total <= 0 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                FlowHeader(title: "New Split", onBack: onBack)

                StepIndicator(currentStep: 1)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)

                sectionLabel("What are you splitting?", top: 0)
                SplitNameField(draft: $draft, showIconPicker: $showIconPicker, placeholder: "e.g. Dinner with Friends")

                sectionLabel("Total Amount")
                TotalAmountField(draft: $draft)

                if totalIsInvalid {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.circle")
                        Text("Enter an amount greater than \(Money.symbol)0")
                    }
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(HHColor.error)
                    .padding(.top, 8)
                }

                sectionLabel("Split Type")
                SplitTypePicker(mode: draft.mode) { draft.setMode($0) }

                sectionLabel("Number of People")
                HStack(spacing: 10) {
                    stepperButton(systemName: "minus", label: "Remove a person") { removePerson() }
                    Text("\(draft.people.count)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(HHColor.textPrimary)
                        .frame(maxWidth: .infinity)
                        .accessibilityLabel("\(draft.people.count) people")
                    stepperButton(systemName: "plus", label: "Add a person") { addPerson() }
                }
                .padding(8)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .hhCardShadow()

                if draft.mode == .equal {
                    HStack(spacing: 13) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .fill(HHColor.primaryGreen)
                                .frame(width: 40, height: 40)
                            Image(systemName: "divide")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Each person pays")
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundColor(Color(hex: "3F6B52"))
                            Text(Money.format(draft.perPerson))
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(HHColor.primaryGreenDark)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 17)
                    .padding(.vertical, 15)
                    .background(HHColor.pillGreenBg)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .padding(.top, 16)
                    .transition(.opacity)
                }

                PrimaryButton(title: "Next", enabled: draft.isDetailsStepValid, action: onNext)
                    .padding(.top, 22)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func sectionLabel(_ text: String, top: CGFloat = 20) -> some View {
        Text(text)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(HHColor.textPrimary)
            .padding(.top, top)
            .padding(.bottom, 8)
    }

    private func stepperButton(systemName: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(HHColor.neutralButtonBg)
                    .frame(width: 46, height: 44)
                Image(systemName: systemName)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(HHColor.primaryGreen)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func addPerson() {
        let names = ["Mark", "John", "Anna", "Bea", "Paolo", "Liza", "Ken", "Migs"]
        let n = draft.people.count
        let name = n - 1 >= 0 && n - 1 < names.count ? names[n - 1] : "Person \(n + 1)"
        draft.addPerson(named: name)
    }

    private func removePerson() {
        guard draft.people.count > 1, let last = draft.people.last, !last.isYou else { return }
        draft.removePerson(id: last.id)
    }
}

/// Icon button + name field (New Split step 1 and Edit Split).
struct SplitNameField: View {
    @Binding var draft: NewSplitDraft
    @Binding var showIconPicker: Bool
    var placeholder: String = ""

    var body: some View {
        HStack(spacing: 11) {
            Button(action: { showIconPicker = true }) {
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(HHColor.neutralButtonBg)
                        .frame(width: 40, height: 40)
                        .overlay(Text(draft.icon).font(.system(size: 19)))
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 13))
                        .foregroundColor(HHColor.primaryGreen)
                        .background(Circle().fill(Color.white))
                        .offset(x: 3, y: 3)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Change icon")
            TextField(placeholder, text: $draft.name)
                .font(.system(size: 16, weight: .medium))
                .textInputAutocapitalization(.words)
        }
        .padding(.horizontal, 8)
        .frame(height: 56)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .hhCardShadow()
        .onChange(of: draft.name) { _, newValue in
            if !draft.iconPicked {
                draft.icon = NewSplitDraft.iconFor(name: newValue)
            }
        }
    }
}

/// Currency symbol + big total field (New Split step 1 and Edit Split).
struct TotalAmountField: View {
    @Binding var draft: NewSplitDraft

    var body: some View {
        HStack(spacing: 10) {
            Text(Money.symbol)
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(HHColor.primaryGreen)
            TextField("0.00", text: $draft.totalText)
                .keyboardType(.decimalPad)
                .font(.system(size: 24, weight: .bold))
                .accessibilityLabel("Total amount")
        }
        .padding(.horizontal, 15)
        .frame(height: 58)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .hhCardShadow()
        .onChange(of: draft.totalText) { _, _ in draft.rebalance() }
    }
}

/// Shared header used across every step of the New Split flow.
struct FlowHeader: View {
    let title: String
    var onBack: () -> Void

    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(HHColor.primaryGreen)
                    .frame(width: 44, height: 44, alignment: .leading)
            }
            .accessibilityLabel("Back")
            Spacer()
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(HHColor.textPrimary)
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
        .frame(height: 44)
    }
}

#Preview {
    NewSplitDetailsStepView(draft: .constant(SplitStore().blankDraft()), showIconPicker: .constant(false), onBack: {}, onNext: {})
}
