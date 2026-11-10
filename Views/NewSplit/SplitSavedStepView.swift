import SwiftUI

struct SplitSavedStepView: View {
    let split: SplitItem
    var onViewDetails: () -> Void
    var onDone: () -> Void

    @State private var popped = false

    private var metaText: String {
        let count = split.people.count
        let people = "\(count) \(count == 1 ? "person" : "people")"
        return split.isEqualSplit
            ? "\(people) \u{00B7} \(Money.format(split.perPerson)) each"
            : "\(people) \u{00B7} custom amounts"
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(HHColor.primaryGreen)
                    .frame(width: 92, height: 92)
                    .shadow(color: HHColor.primaryGreen.opacity(0.3), radius: 20, x: 0, y: 14)
                Image(systemName: "checkmark")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.white)
            }
            .scaleEffect(popped ? 1 : 0.6)
            .opacity(popped ? 1 : 0)
            .padding(.top, 40)
            .accessibilityHidden(true)

            Text("Split Saved!")
                .font(.system(size: 27, weight: .bold))
                .foregroundColor(HHColor.textPrimary)
                .padding(.top, 22)

            Text(split.name)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(HHColor.textBody)
                .padding(.top, 14)

            Text(Money.format(split.total))
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(HHColor.textPrimary)
                .padding(.top, 6)

            Text(metaText)
                .font(.system(size: 13))
                .foregroundColor(HHColor.textMuted)
                .padding(.top, 6)

            PrimaryButton(title: "View Details", height: 52, action: onViewDetails)
                .padding(.top, 30)

            Button(action: onDone) {
                Text("Done")
                    .font(.system(size: 16.5, weight: .semibold))
                    .foregroundColor(HHColor.primaryGreen)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(HHColor.pillGreenBg)
                    .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
            }
            .buttonStyle(HHPressStyle())
            .padding(.top, 11)

            Text("Good food. Better friends. \u{1F49A}")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(HHColor.textMuted)
                .padding(.top, 26)

            Spacer()
        }
        .padding(.horizontal, 24)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.6)) { popped = true }
        }
    }
}

#Preview {
    SplitSavedStepView(
        split: SplitItem(name: "Dinner", icon: "🍽", date: Date(), total: 1200, people: [Person(name: "Kurt", isYou: true, amount: 600), Person(name: "Mark", amount: 600)]),
        onViewDetails: {},
        onDone: {}
    )
}
