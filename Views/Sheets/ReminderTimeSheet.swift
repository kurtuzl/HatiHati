import SwiftUI

/// "Reminder Time" sheet: hour and minute steppers, AM/PM, quick presets.
struct ReminderTimeSheet: View {
    @EnvironmentObject var store: SplitStore
    @Environment(\.dismiss) private var dismiss

    @State private var hour = 8
    @State private var minute = 0
    @State private var isPM = true

    private let presets: [(label: String, hour: Int, minute: Int, isPM: Bool)] = [
        ("Morning", 8, 0, false),
        ("Noon", 12, 0, true),
        ("Evening", 6, 0, true),
        ("Night", 9, 0, true)
    ]

    var body: some View {
        VStack(spacing: 0) {
            SheetGrabber()
            SheetTitle(title: "Reminder Time", subtitle: "We\u{2019}ll nudge you about unpaid splits at this time.")

            HStack(spacing: 10) {
                wheel(value: String(hour), label: "Hour",
                      up: { hour = hour % 12 + 1 },
                      down: { hour = hour == 1 ? 12 : hour - 1 })
                Text(":")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(HHColor.textPrimary)
                wheel(value: String(format: "%02d", minute), label: "Minute",
                      up: { minute = (minute + 15) % 60 },
                      down: { minute = (minute + 45) % 60 })
                VStack(spacing: 6) {
                    amPmButton("AM", selected: !isPM) { isPM = false }
                    amPmButton("PM", selected: isPM) { isPM = true }
                }
                .padding(.leading, 6)
            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .hhCardShadow()
            .padding(.top, 16)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(presets, id: \.label) { preset in
                    Button {
                        hour = preset.hour
                        minute = preset.minute
                        isPM = preset.isPM
                    } label: {
                        Text("\(preset.label) \u{00B7} \(SplitStore.timeLabel(hour: preset.hour, minute: preset.minute, isPM: preset.isPM))")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(HHColor.textBody)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(HHColor.outlineBorder, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 12)

            PrimaryButton(title: "Set \(SplitStore.timeLabel(hour: hour, minute: minute, isPM: isPM))", height: 52) {
                store.reminderHour = hour
                store.reminderMinute = minute
                store.reminderIsPM = isPM
                dismiss()
            }
            .padding(.top, 16)

            SecondaryTextButton(title: "Cancel") { dismiss() }
                .padding(.top, 4)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .onAppear {
            hour = store.reminderHour
            minute = store.reminderMinute
            isPM = store.reminderIsPM
        }
        .hhSheet([.large])
    }

    private func wheel(value: String, label: String, up: @escaping () -> Void, down: @escaping () -> Void) -> some View {
        VStack(spacing: 4) {
            Button(action: up) {
                Image(systemName: "chevron.up")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(HHColor.primaryGreen)
                    .frame(width: 56, height: 36)
            }
            .accessibilityLabel("Increase \(label.lowercased())")
            Text(value)
                .font(.system(size: 34, weight: .bold))
                .monospacedDigit()
                .foregroundColor(HHColor.textPrimary)
                .frame(width: 64, height: 52)
                .background(HHColor.inputBg)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityLabel("\(label) \(value)")
            Button(action: down) {
                Image(systemName: "chevron.down")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(HHColor.primaryGreen)
                    .frame(width: 56, height: 36)
            }
            .accessibilityLabel("Decrease \(label.lowercased())")
        }
    }

    private func amPmButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(selected ? .white : HHColor.textSecondary)
                .frame(width: 52, height: 40)
                .background(selected ? HHColor.primaryGreen : HHColor.segmentBg)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

#Preview {
    Text("Preview").sheet(isPresented: .constant(true)) {
        ReminderTimeSheet().environmentObject(SplitStore())
    }
}
