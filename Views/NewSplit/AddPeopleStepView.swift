import SwiftUI

struct AddPeopleStepView: View {
    @Binding var draft: NewSplitDraft
    var onBack: () -> Void
    var onNext: () -> Void

    @State private var showAddPerson = false
    @State private var newPersonName = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                FlowHeader(title: "Add People", onBack: onBack)

                StepIndicator(currentStep: 2)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)

                Text("Add members to this split")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(HHColor.textPrimary)
                    .padding(.bottom, 9)

                VStack(spacing: 0) {
                    ForEach(Array(draft.people.enumerated()), id: \.element.id) { index, person in
                        HStack(spacing: 12) {
                            AvatarView(initial: person.initial, index: index)
                            Text(person.displayName)
                                .font(.system(size: 15.5, weight: .medium))
                                .foregroundColor(HHColor.textPrimary)
                            Spacer()
                            if !person.isYou {
                                Button(action: { removePerson(person) }) {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(HHColor.textFaint)
                                        .frame(width: 26, height: 26)
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                    }

                    Button(action: { showAddPerson = true }) {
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
                    .padding(.top, 4)
                }
                .padding(6)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .hhCardShadow()

                HStack {
                    Text("Total")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(HHColor.textPrimary)
                    Spacer()
                    Text(Money.format(draft.total))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(HHColor.textPrimary)
                }
                .padding(.horizontal, 4)
                .padding(.top, 18)

                Text("Everyone pays an equal share: \(Money.format(draft.perPerson)) each.")
                    .font(.system(size: 12.5))
                    .foregroundColor(HHColor.textMuted)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .padding(.top, 10)

                Button(action: onNext) {
                    Text("Next")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(draft.isPeopleStepValid ? .white : HHColor.disabledFg)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(draft.isPeopleStepValid ? HHColor.primaryGreen : HHColor.disabledBg)
                        .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                }
                .disabled(!draft.isPeopleStepValid)
                .padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .sheet(isPresented: $showAddPerson) {
            AddPersonSheet(name: $newPersonName) { name in
                let trimmed = name.trimmingCharacters(in: .whitespaces)
                guard !trimmed.isEmpty else { return }
                draft.people.append(Person(name: trimmed))
                newPersonName = ""
                showAddPerson = false
            } onCancel: {
                newPersonName = ""
                showAddPerson = false
            }
            .presentationDetents([.height(260)])
        }
    }

    private func removePerson(_ person: Person) {
        draft.people.removeAll { $0.id == person.id }
    }
}

#Preview {
    AddPeopleStepView(draft: .constant({
        var d = NewSplitDraft()
        d.name = "Dinner"
        d.totalText = "1200"
        d.people = [Person(name: "Kurt", isYou: true), Person(name: "Mark")]
        return d
    }()), onBack: {}, onNext: {})
}
