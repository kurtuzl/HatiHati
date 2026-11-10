import SwiftUI

/// "Split Date" sheet: a calendar (no future dates), Today / Yesterday shortcuts
/// and a "Set <date>" button.
struct DatePickerSheet: View {
    @Binding var date: Date
    @Environment(\.dismiss) private var dismiss

    private var label: String {
        SplitItem.fullDayFormatter.string(from: date)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                SheetGrabber()
                SheetTitle(title: "Split Date", subtitle: "When did this expense happen?")

                DatePicker("Split date", selection: $date, in: ...Date(), displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .tint(HHColor.primaryGreen)
                    .padding(10)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .hhCardShadow()
                    .padding(.top, 16)

                HStack(spacing: 8) {
                    shortcut("Today", daysAgo: 0)
                    shortcut("Yesterday", daysAgo: 1)
                }
                .padding(.top, 12)

                PrimaryButton(title: "Set \(label)", height: 52) { dismiss() }
                    .padding(.top, 16)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .hhSheet([.large])
    }

    private func shortcut(_ title: String, daysAgo: Int) -> some View {
        let target = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()
        let selected = Calendar.current.isDate(date, inSameDayAs: target)
        return Button {
            date = target
        } label: {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(selected ? HHColor.primaryGreen : HHColor.textBody)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(selected ? HHColor.pillGreenBg : Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(selected ? HHColor.primaryGreen : HHColor.outlineBorder, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    Text("Preview").sheet(isPresented: .constant(true)) {
        DatePickerSheet(date: .constant(Date()))
    }
}
