import SwiftUI

/// Step 1: what it is, the total, and Equal or Custom. People are added in step 2.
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
