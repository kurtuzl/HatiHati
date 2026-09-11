import SwiftUI

struct AddPersonSheet: View {
    @Binding var name: String
    var onAdd: (String) -> Void
    var onCancel: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color(hex: "D9D6CA"))
                .frame(width: 38, height: 5)
                .padding(.top, 12)
                .padding(.bottom, 16)

            Text("Add Person")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(HHColor.textPrimary)
            Text("Who else is in on this bill?")
                .font(.system(size: 13.5))
                .foregroundColor(HHColor.textMuted)
                .padding(.top, 6)

            TextField("Name", text: $name)
                .font(.system(size: 16, weight: .medium))
                .focused($focused)
                .padding(.horizontal, 15)
                .frame(height: 52)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .hhCardShadow()
                .padding(.top, 18)

            Button(action: { onAdd(name) }) {
                Text("Add to Split")
                    .font(.system(size: 16.5, weight: .semibold))
                    .foregroundColor(name.trimmingCharacters(in: .whitespaces).isEmpty ? HHColor.disabledFg : .white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(name.trimmingCharacters(in: .whitespaces).isEmpty ? HHColor.disabledBg : HHColor.primaryGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            .padding(.top, 16)

            Button(action: onCancel) {
                Text("Cancel")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(HHColor.textSecondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
            .padding(.top, 6)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .background(HHColor.background)
        .onAppear { focused = true }
    }
}

#Preview {
    AddPersonSheet(name: .constant(""), onAdd: { _ in }, onCancel: {})
}
