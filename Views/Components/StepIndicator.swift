import SwiftUI

struct StepIndicator: View {
    let currentStep: Int // 1, 2, or 3
    private let steps = [(1, "Details"), (2, "People"), (3, "Review")]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(steps, id: \.0) { step, name in
                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(isDoneOrActive(step) ? HHColor.primaryGreen : HHColor.background)
                            .overlay(
                                Circle().stroke(isDoneOrActive(step) ? HHColor.primaryGreen : Color(hex: "DCDACE"), lineWidth: 1.6)
                            )
                            .frame(width: 26, height: 26)
                        if currentStep > step {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white)
                        } else {
                            Text("\(step)")
                                .font(.system(size: 12.5, weight: .semibold))
                                .foregroundColor(isDoneOrActive(step) ? .white : HHColor.textFaint)
                        }
                    }
                    Text(name)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(isDoneOrActive(step) ? HHColor.primaryGreen : HHColor.textFaint)
                }
                .frame(width: 72)
            }
        }
    }

    private func isDoneOrActive(_ step: Int) -> Bool {
        currentStep >= step
    }
}
