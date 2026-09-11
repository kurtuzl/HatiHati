import SwiftUI

struct ReviewSplitStepView: View {
    @Binding var draft: NewSplitDraft
    var onBack: () -> Void
    var onSave: () -> Void

    private var todayLabel: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: Date())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                FlowHeader(title: "Review Split", onBack: onBack)

                StepIndicator(currentStep: 3)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)

                VStack(spacing: 5) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(Color.white)
                            .frame(width: 74, height: 74)
                            .hhCardShadow()
                        Text(draft.icon).font(.system(size: 38))
                    }
                    Text(draft.name.isEmpty ? "Untitled Split" : draft.name)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(HHColor.textPrimary)
                    Text(Money.format(draft.total))
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(HHColor.textPrimary)
                    Text("Equal split \u{00B7} \(draft.people.count) \(draft.people.count == 1 ? "person" : "people")")
                        .font(.system(size: 12.5))
                        .foregroundColor(HHColor.textMuted)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 16)

                VStack(spacing: 0) {
                    ForEach(Array(draft.people.enumerated()), id: \.element.id) { index, person in
                        HStack(spacing: 12) {
                            AvatarView(initial: person.initial, index: index, size: 32)
                            Text(person.displayName)
                                .font(.system(size: 15.5, weight: .medium))
                                .foregroundColor(HHColor.textPrimary)
                            Spacer()
                            Text(Money.format(draft.perPerson))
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

                HStack(spacing: 11) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(HHColor.pillGreenBgLight)
                            .frame(width: 30, height: 30)
                        Image(systemName: "calendar")
                            .font(.system(size: 14))
                            .foregroundColor(HHColor.primaryGreen)
                    }
                    Text("Date")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(HHColor.textPrimary)
                    Spacer()
                    Text(todayLabel)
                        .font(.system(size: 14.5))
                        .foregroundColor(HHColor.textMuted)
                }
                .padding(.horizontal, 15)
                .frame(height: 58)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .hhCardShadow()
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

                Button(action: onSave) {
                    Text("Save Split")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(HHColor.primaryGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                        .hhPrimaryShadow()
                }
                .padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
    }
}

#Preview {
    ReviewSplitStepView(draft: .constant({
        var d = NewSplitDraft()
        d.name = "Dinner"
        d.totalText = "1200"
        d.people = [Person(name: "Kurt", isYou: true), Person(name: "Mark")]
        return d
    }()), onBack: {}, onSave: {})
}
