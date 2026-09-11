import SwiftUI

struct IconPickerSheet: View {
    @Binding var selected: String
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color(hex: "D9D6CA"))
                .frame(width: 38, height: 5)
                .padding(.top, 12)
                .padding(.bottom, 14)

            Text("Choose an Icon")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(HHColor.textPrimary)
            Text("Pick the emoji for this split")
                .font(.system(size: 13))
                .foregroundColor(HHColor.textMuted)
                .padding(.top, 5)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(NewSplitDraft.iconChoices, id: \.self) { emoji in
                    Button(action: { selected = emoji }) {
                        Text(emoji)
                            .font(.system(size: 24))
                            .frame(height: 50)
                            .frame(maxWidth: .infinity)
                            .background(selected == emoji ? HHColor.pillGreenBgLight : Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .stroke(selected == emoji ? HHColor.primaryGreen : Color(hex: "EBEDE6"), lineWidth: 1.8)
                            )
                    }
                }
            }
            .padding(.top, 18)

            Button(action: { dismiss() }) {
                Text("Done")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(HHColor.primaryGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .padding(.top, 18)
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 24)
        .background(HHColor.background)
    }
}

#Preview {
    IconPickerSheet(selected: .constant("🍕"))
}
