import SwiftUI

/// Members card used by Add People and Edit Split: editable names, a custom
/// amount box (AUTO / FIXED) in Custom mode, remove buttons, and Add Person.
struct PeopleEditor: View {
    @EnvironmentObject var store: SplitStore
    @Binding var draft: NewSplitDraft
    /// Edit Split shows each person's equal share on the right.
    var showEqualAmounts: Bool = false
    var onAddPerson: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach($draft.people) { $person in
                row(for: $person)
            }

            Button(action: onAddPerson) {
                HStack(spacing: 7) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .bold))
                    Text("Add Person")
                        .font(.system(size: 14.5, weight: .semibold))
                }
                .foregroundColor(HHColor.primaryGreen)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(HHColor.pillGreenBgLight)
                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            }
            .buttonStyle(HHPressStyle())
            .padding(.top, 4)
        }
        .padding(6)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .hhCardShadow()
    }

    private func row(for person: Binding<Person>) -> some View {
        let p = person.wrappedValue
        let index = draft.people.firstIndex { $0.id == p.id } ?? 0
        return HStack(spacing: 10) {
            AvatarView(initial: p.initial, index: index, size: 34, photo: store.photo(for: p.name, isYou: p.isYou))

            TextField("Name", text: person.name)
                .font(.system(size: 15.5, weight: .medium))
                .foregroundColor(HHColor.textPrimary)
                .textInputAutocapitalization(.words)
                .disabled(p.isYou)

            if p.isYou {
                Text("You")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(HHColor.primaryGreen)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(HHColor.pillGreenBg)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            }

            if draft.mode == .custom {
                amountBox(for: p)
            } else if showEqualAmounts {
                Text(Money.format(draft.perPerson))
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
            }

            if p.isYou {
                Color.clear.frame(width: 28, height: 28)
            } else {
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { draft.removePerson(id: p.id) }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(HHColor.textFaint)
                        .frame(width: 28, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove \(p.name)")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
    }

    private func amountBox(for p: Person) -> some View {
        let text = Binding<String>(
            get: { draft.people.first { $0.id == p.id }?.amountText ?? "" },
            set: { draft.setAmount($0, for: p.id) }
        )
        return VStack(alignment: .trailing, spacing: 3) {
            HStack(spacing: 3) {
                Text(Money.symbol)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(p.locked ? HHColor.primaryGreen : HHColor.textMuted)
                TextField("0.00", text: text)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(p.locked ? HHColor.textPrimary : HHColor.textSecondary)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 68)
                    .accessibilityLabel("Amount for \(p.name)")
            }
            .padding(.horizontal, 8)
            .frame(height: 34)
            .background(p.locked ? Color.white : Color(hex: "F4F7F3"))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(p.locked ? HHColor.primaryGreen : Color.clear, lineWidth: 1.5)
            )

            Text(p.locked ? "FIXED" : "AUTO")
                .font(.system(size: 9.5, weight: .bold))
                .tracking(0.5)
                .foregroundColor(p.locked ? HHColor.primaryGreen : HHColor.iconMuted)
                .padding(.trailing, 4)
        }
    }
}
