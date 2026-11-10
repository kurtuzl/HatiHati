import SwiftUI

/// Currency picker from Settings. Changing it updates every amount in the app.
struct CurrencySheet: View {
    @EnvironmentObject var store: SplitStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetGrabber()
            SheetTitle(title: "Currency", subtitle: "Used for all amounts across Hati-Hati.")

            VStack(spacing: 0) {
                ForEach(Array(Money.currencies.enumerated()), id: \.element.id) { index, currency in
                    let active = currency.code == store.currencyCode
                    Button {
                        store.currencyCode = currency.code
                    } label: {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(HHColor.pillGreenBgLight)
                                .frame(width: 36, height: 36)
                                .overlay(
                                    Text(currency.symbol)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(HHColor.primaryGreen)
                                )
                            VStack(alignment: .leading, spacing: 2) {
                                Text(currency.name)
                                    .font(.system(size: 15.5, weight: .medium))
                                    .foregroundColor(HHColor.textPrimary)
                                Text(currency.code)
                                    .font(.system(size: 12.5))
                                    .foregroundColor(HHColor.textMuted)
                            }
                            Spacer()
                            if active {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(HHColor.primaryGreen)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(active ? .isSelected : [])

                    if index < Money.currencies.count - 1 {
                        Rectangle().fill(HHColor.divider).frame(height: 1).padding(.leading, 62)
                    }
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .hhCardShadow()
            .padding(.top, 16)

            PrimaryButton(title: "Done", height: 52) { dismiss() }
                .padding(.top, 16)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
        .hhSheet([.large])
    }
}

#Preview {
    Text("Preview").sheet(isPresented: .constant(true)) {
        CurrencySheet().environmentObject(SplitStore())
    }
}
