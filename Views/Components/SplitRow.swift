import SwiftUI

struct SplitRow: View {
    let split: SplitItem

    private var statusText: String {
        split.allPaid ? "Completed" : "\(split.paidCount)/\(split.people.count) paid"
    }

    private var statusColor: Color {
        split.allPaid ? HHColor.primaryGreen : HHColor.pending
    }

    private var metaText: String {
        let peopleWord = split.people.count == 1 ? "person" : "people"
        return "\(split.dayLabel) \u{00B7} \(split.people.count) \(peopleWord)"
    }

    var body: some View {
        HStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(HHColor.pillGreenBgLight)
                    .frame(width: 42, height: 42)
                Text(split.icon)
                    .font(.system(size: 21))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(split.name)
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                    .lineLimit(1)
                Text(metaText)
                    .font(.system(size: 12.5))
                    .foregroundColor(HHColor.textMuted)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text(Money.format(split.total))
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                Text(statusText)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(statusColor)
            }
        }
        .padding(.vertical, 13)
        .padding(.horizontal, 14)
        .contentShape(Rectangle())
    }
}
