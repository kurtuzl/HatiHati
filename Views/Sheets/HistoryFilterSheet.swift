import SwiftUI

/// "Filter & Sort" sheet for History. Changes apply when you tap "Show N splits".
struct HistoryFilterSheet: View {
    @EnvironmentObject var store: SplitStore
    @Environment(\.dismiss) private var dismiss

    @State private var status: HistoryStatus = .all
    @State private var sort: HistorySort = .newest
    @Namespace private var pill

    var body: some View {
        let count = store.historyCount(status: status)
        return VStack(alignment: .leading, spacing: 0) {
            SheetGrabber()
                .frame(maxWidth: .infinity)
            SheetTitle(title: "Filter & Sort", subtitle: "Narrow down your split history.")

            FieldLabel(text: "STATUS", top: 18)
            HStack(spacing: 4) {
                ForEach(HistoryStatus.allCases, id: \.self) { option in
                    let selected = status == option
                    Button {
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.8)) { status = option }
                    } label: {
                        Text(option.label)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(selected ? .white : HHColor.textSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 38)
                            .background {
                                if selected {
                                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                                        .fill(HHColor.primaryGreen)
                                        .matchedGeometryEffect(id: "pill", in: pill)
                                }
                            }
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(4)
            .background(HHColor.segmentBg)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            FieldLabel(text: "SORT BY", top: 18)
            VStack(spacing: 0) {
                ForEach(Array(HistorySort.allCases.enumerated()), id: \.element) { index, option in
                    Button {
                        sort = option
                    } label: {
                        HStack {
                            Text(option.label)
                                .font(.system(size: 15.5, weight: .medium))
                                .foregroundColor(HHColor.textPrimary)
                            Spacer()
                            if sort == option {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(HHColor.primaryGreen)
                            }
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 48)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(sort == option ? .isSelected : [])

                    if index < HistorySort.allCases.count - 1 {
                        Rectangle().fill(HHColor.divider).frame(height: 1).padding(.leading, 16)
                    }
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .hhCardShadow()

            HStack(spacing: 10) {
                Button {
                    status = .all
                    sort = .newest
                } label: {
                    Text("Reset")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(HHColor.textBody)
                        .frame(width: 110, height: 52)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(HHColor.outlineBorder, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)

                PrimaryButton(title: "Show \(count) \(count == 1 ? "split" : "splits")", height: 52) {
                    store.historyStatus = status
                    store.historySort = sort
                    dismiss()
                }
            }
            .padding(.top, 20)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
        .onAppear {
            status = store.historyStatus
            sort = store.historySort
        }
        .hhSheet([.large])
    }
}

#Preview {
    Text("Preview").sheet(isPresented: .constant(true)) {
        HistoryFilterSheet().environmentObject(SplitStore())
    }
}
