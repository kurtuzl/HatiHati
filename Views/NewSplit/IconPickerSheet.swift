import SwiftUI

/// "Choose an Icon" sheet: a grid of emoji for the split.
struct IconPickerSheet: View {
    @Binding var selected: String
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        VStack(spacing: 0) {
            SheetGrabber()
            SheetTitle(title: "Choose an Icon", subtitle: "Pick the emoji for this split")

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(NewSplitDraft.iconChoices, id: \.self) { emoji in
                    Button(action: { selected = emoji }) {
                        Text(emoji)
                            .font(.system(size: 24))
                            .frame(height: 50)
                            .frame(maxWidth: .infinity)
                            .background(selected == emoji ? HHColor.pillGreenBg : Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .stroke(selected == emoji ? HHColor.primaryGreen : Color(hex: "EDEFE9"), lineWidth: 1.8)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected == emoji ? .isSelected : [])
                }
            }
            .padding(.top, 18)

            PrimaryButton(title: "Done", height: 50) { dismiss() }
                .padding(.top, 18)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 16)
        .hhSheet([.medium])
    }
}

#Preview {
    Text("Preview").sheet(isPresented: .constant(true)) {
        IconPickerSheet(selected: .constant("🍕"))
    }
}
