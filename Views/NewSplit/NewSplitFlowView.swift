import SwiftUI

struct NewSplitFlowView: View {
    @EnvironmentObject var store: SplitStore
    var onFinished: () -> Void

    @State private var step: Int = 1
    @State private var draft: NewSplitDraft = NewSplitDraft()
    @State private var savedSplit: SplitItem?
    @State private var showIconPicker = false
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                switch step {
                case 1:
                    NewSplitDetailsStepView(
                        draft: $draft,
                        showIconPicker: $showIconPicker,
                        onBack: { onFinished() },
                        onNext: { go(to: 2) }
                    )
                case 2:
                    AddPeopleStepView(
                        draft: $draft,
                        onBack: { go(to: 1) },
                        onNext: { go(to: 3) }
                    )
                case 3:
                    ReviewSplitStepView(
                        draft: $draft,
                        showIconPicker: $showIconPicker,
                        onBack: { go(to: 2) },
                        onSave: {
                            savedSplit = store.addSplit(from: draft)
                            go(to: 4)
                        }
                    )
                default:
                    if let savedSplit {
                        SplitSavedStepView(
                            split: savedSplit,
                            onViewDetails: { path.append(savedSplit.id) },
                            onDone: { onFinished() }
                        )
                    }
                }
            }
            .transition(.asymmetric(
                insertion: .offset(y: 36).combined(with: .opacity),
                removal: .opacity
            ))
            .background(HHColor.background)
            .navigationBarHidden(true)
            .navigationDestination(for: SplitItem.ID.self) { id in
                SplitDetailsView(splitID: id)
            }
        }
        .onAppear {
            if draft.people.isEmpty {
                draft = store.blankDraft()
            }
        }
        .sheet(isPresented: $showIconPicker) {
            IconPickerSheet(selected: Binding(
                get: { draft.icon },
                set: { draft.icon = $0; draft.iconPicked = true }
            ))
        }
    }

    private func go(to newStep: Int) {
        withAnimation(.spring(response: 0.34, dampingFraction: 0.9)) { step = newStep }
    }
}
