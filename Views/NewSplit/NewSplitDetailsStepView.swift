import SwiftUI

struct NewSplitDetailsStepView: View {
    @Binding var draft: NewSplitDraft
    @Binding var showIconPicker: Bool
    var onBack: () -> Void
    var onNext: () -> Void

    @FocusState private var totalFocused: Bool
    private var totalIsInvalid: Bool { !draft.totalText.isEmpty && draft.total <= 0 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                FlowHeader(title: "New Split", onBack: onBack)

                StepIndicator(currentStep: 1)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)

                Text("What are you splitting?")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                    .padding(.bottom, 8)

                HStack(spacing: 11) {
                    Button(action: { showIconPicker = true }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(HHColor.neutralButtonBg)
                                .frame(width: 38, height: 38)
                            Text(draft.icon).font(.system(size: 19))
                        }
                    }
                    TextField("e.g. Dinner with Friends", text: $draft.name)
                        .font(.system(size: 16, weight: .medium))
                }
                .padding(.horizontal, 7)
                .frame(height: 56)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .hhCardShadow()

                Text("Total Amount")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                    .padding(.top, 20)
                    .padding(.bottom, 8)

                HStack(spacing: 10) {
                    Text("\u{20B1}")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(HHColor.primaryGreen)
                    TextField("0.00", text: $draft.totalText)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 24, weight: .bold))
                        .focused($totalFocused)
                }
                .padding(.horizontal, 15)
                .frame(height: 58)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .hhCardShadow()

                if totalIsInvalid {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.circle")
                        Text("Enter an amount greater than \u{20B1}0")
                    }
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(HHColor.error)
                    .padding(.top, 8)
                }

                Text("Number of People")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                    .padding(.top, 20)
                    .padding(.bottom, 8)

                HStack(spacing: 10) {
                    stepperButton(systemName: "minus") { removePerson() }
                    Text("\(draft.people.count)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(HHColor.textPrimary)
                        .frame(maxWidth: .infinity)
                    stepperButton(systemName: "plus") { addPerson() }
                }
                .padding(8)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .hhCardShadow()

                HStack(spacing: 13) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(HHColor.primaryGreen)
                            .frame(width: 40, height: 40)
                        Image(systemName: "divide.circle.fill")
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Each person pays")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundColor(Color(hex: "3F6B52"))
                        Text(Money.format(draft.perPerson))
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(HHColor.primaryGreenDark)
                    }
                }
                .padding(.horizontal, 17)
                .padding(.vertical, 15)
                .background(HHColor.pillGreenBg)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding(.top, 16)

                Button(action: onNext) {
                    Text("Next")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(draft.isDetailsStepValid ? .white : HHColor.disabledFg)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(draft.isDetailsStepValid ? HHColor.primaryGreen : HHColor.disabledBg)
                        .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                }
                .disabled(!draft.isDetailsStepValid)
                .padding(.top, 22)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .onChange(of: draft.name) { _, newValue in
            if draft.icon == "🧾" || draft.icon.isEmpty {
                draft.icon = NewSplitDraft.iconFor(name: newValue)
            }
        }
    }

    private func stepperButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(HHColor.neutralButtonBg)
                    .frame(width: 46, height: 42)
                Image(systemName: systemName)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(HHColor.primaryGreen)
            }
        }
    }

    private func addPerson() {
        let names = ["Mark", "John", "Anna", "Bea", "Paolo", "Liza", "Ken", "Mia"]
        let idx = draft.people.count - 1
        let name = idx >= 0 && idx < names.count ? names[idx] : "Person \(draft.people.count + 1)"
        draft.people.append(Person(name: name))
    }

    private func removePerson() {
        guard draft.people.count > 1 else { return }
        draft.people.removeLast()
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
                    .frame(width: 34, height: 34)
            }
            Spacer()
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(HHColor.textPrimary)
            Spacer()
            Color.clear.frame(width: 34, height: 34)
        }
        .frame(height: 44)
    }
}

#Preview {
    NewSplitDetailsStepView(draft: .constant(NewSplitDraft()), showIconPicker: .constant(false), onBack: {}, onNext: {})
}
