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
                        onNext: { step = 2 }
                    )
                case 2:
                    AddPeopleStepView(
                        draft: $draft,
                        onBack: { step = 1 },
                        onNext: { step = 3 }
                    )
                case 3:
                    ReviewSplitStepView(
                        draft: $draft,
                        onBack: { step = 2 },
                        onSave: {
                            savedSplit = store.addSplit(from: draft)
                            step = 4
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
            IconPickerSheet(selected: $draft.icon)
        }
    }
}
