import SwiftUI

struct SplitSavedStepView: View {
    let split: SplitItem
    var onViewDetails: () -> Void
    var onDone: () -> Void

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
            .padding(.top, 40)

            Text("Split Saved!")
                .font(.system(size: 27, weight: .bold))
                .foregroundColor(HHColor.textPrimary)
                .padding(.top, 22)

            Text(split.name)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(hex: "4C5A51"))
                .padding(.top, 14)

            Text(Money.format(split.total))
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(HHColor.textPrimary)
                .padding(.top, 6)

            Text("Split \(draftMeta)")
                .font(.system(size: 13))
                .foregroundColor(HHColor.textMuted)
                .padding(.top, 6)

            Button(action: onViewDetails) {
                Text("View Details")
                    .font(.system(size: 16.5, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(HHColor.primaryGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                    .hhPrimaryShadow()
            }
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
            .padding(.top, 11)

            Text("Good food. Better friends. \u{1F49A}")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(HHColor.textMuted)
                .padding(.top, 26)

            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private var draftMeta: String {
        let peopleWord = split.people.count == 1 ? "person" : "people"
        return "evenly among \(split.people.count) \(peopleWord)"
    }
}

#Preview {
    SplitSavedStepView(
        split: SplitItem(name: "Dinner", icon: "🍽", date: Date(), total: 1200, people: [Person(name: "Kurt", isYou: true, amount: 600), Person(name: "Mark", amount: 600)]),
        onViewDetails: {},
        onDone: {}
    )
}
