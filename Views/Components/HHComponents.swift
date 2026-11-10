import SwiftUI
import PhotosUI
import UIKit

// MARK: - Headers

/// Back chevron + centered title (+ optional trailing button) for pushed screens.
struct ScreenHeader<Trailing: View>: View {
    let title: String
    var onBack: (() -> Void)?
    @ViewBuilder var trailing: () -> Trailing
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack {
            Button {
                if let onBack { onBack() } else { dismiss() }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(HHColor.primaryGreen)
                    .frame(width: 44, height: 44, alignment: .leading)
            }
            .accessibilityLabel("Back")
            Spacer()
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(HHColor.textPrimary)
            Spacer()
            trailing()
                .frame(minWidth: 44, alignment: .trailing)
        }
        .frame(height: 44)
    }
}

extension ScreenHeader where Trailing == EmptyView {
    init(title: String, onBack: (() -> Void)? = nil) {
        self.title = title
        self.onBack = onBack
        self.trailing = { EmptyView() }
    }
}

/// Small rounded bar at the top of a bottom sheet.
struct SheetGrabber: View {
    var body: some View {
        Capsule()
            .fill(Color(hex: "D9D6CA"))
            .frame(width: 38, height: 5)
            .padding(.top, 12)
            .padding(.bottom, 14)
            .accessibilityHidden(true)
    }
}

/// Title + subtitle at the top of a bottom sheet.
struct SheetTitle: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(spacing: 5) {
            Text(title)
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(HHColor.textPrimary)
            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 13.5))
                    .foregroundColor(HHColor.textMuted)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Buttons

/// Full-width green button; grey and disabled when `enabled` is false.
struct PrimaryButton: View {
    let title: String
    var enabled: Bool = true
    var height: CGFloat = 54
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(enabled ? .white : HHColor.disabledFg)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background(enabled ? HHColor.primaryGreen : HHColor.disabledBg)
                .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                .shadow(color: enabled ? HHColor.primaryGreen.opacity(0.26) : .clear, radius: 14, x: 0, y: 10)
        }
        .buttonStyle(HHPressStyle())
        .disabled(!enabled)
    }
}

/// Text-only button used for "Cancel" in sheets.
struct SecondaryTextButton: View {
    let title: String
    var color: Color = HHColor.textSecondary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(color)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Form pieces

struct FieldLabel: View {
    let text: String
    var top: CGFloat = 18

    var body: some View {
        Text(text)
            .font(.system(size: 11.5, weight: .semibold))
            .tracking(0.7)
            .foregroundColor(HHColor.textMuted)
            .padding(.horizontal, 4)
            .padding(.top, top)
            .padding(.bottom, 7)
    }
}

/// Icon + field in a light rounded box (Sign In, Profile, Change Password).
struct HHInputBox<Content: View>: View {
    let icon: String
    var borderColor: Color = HHColor.inputBorder
    var background: Color = HHColor.inputBg
    @ViewBuilder var content: () -> Content

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundColor(HHColor.iconMuted)
                .frame(width: 18)
                .accessibilityHidden(true)
            content()
        }
        .font(.system(size: 15.5, weight: .medium))
        .foregroundColor(HHColor.textPrimary)
        .padding(.horizontal, 14)
        .frame(height: 52)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(borderColor, lineWidth: 1)
        )
    }
}

/// Red rounded message used for form errors.
struct ErrorBanner: View {
    let message: String

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 14))
            Text(message)
                .font(.system(size: 12.5, weight: .medium))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundColor(HHColor.error)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(HHColor.errorBg)
        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
    }
}

/// Small red line under a field.
struct InlineError: View {
    let message: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 11.5))
            Text(message)
                .font(.system(size: 12, weight: .medium))
        }
        .foregroundColor(HHColor.error)
        .padding(.horizontal, 4)
        .padding(.top, 6)
    }
}

/// Three-bar password strength meter. `minimum` is the length that counts as "Good".
struct StrengthMeter: View {
    let password: String
    var minimum: Int = 6

    var body: some View {
        let length = password.count
        let strong = length >= 10 && password.contains { !$0.isLetter }
        let label = length == 0 ? "" : (length < minimum ? "Weak" : (strong ? "Strong" : "Good"))
        return HStack(spacing: 5) {
            bar(length >= 1 ? HHColor.strengthWeak : HHColor.strengthTrack)
            bar(length >= minimum ? HHColor.primaryGreen : HHColor.strengthTrack)
            bar(strong ? HHColor.primaryGreen : HHColor.strengthTrack)
            Text(label)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundColor(HHColor.textMuted)
                .frame(minWidth: 44, alignment: .trailing)
                .padding(.leading, 4)
        }
        .animation(.easeOut(duration: 0.2), value: length)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label.isEmpty ? "Password strength" : "Password strength: \(label)")
    }

    private func bar(_ color: Color) -> some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(height: 4)
            .frame(maxWidth: .infinity)
    }
}

/// Green on/off switch used in Settings.
struct HHToggle: View {
    @Binding var isOn: Bool
    let label: String

    var body: some View {
        Toggle(label, isOn: $isOn)
            .labelsHidden()
            .tint(HHColor.primaryGreen)
    }
}

// MARK: - Split pieces

/// Equal / Custom switch with a sliding green pill.
struct SplitTypePicker: View {
    let mode: SplitMode
    let onChange: (SplitMode) -> Void
    @Namespace private var pill

    var body: some View {
        HStack(spacing: 4) {
            option("Equal", .equal)
            option("Custom", .custom)
        }
        .padding(4)
        .background(HHColor.segmentBg)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func option(_ title: String, _ value: SplitMode) -> some View {
        let selected = mode == value
        return Button {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.8)) { onChange(value) }
        } label: {
            Text(title)
                .font(.system(size: 14.5, weight: .semibold))
                .foregroundColor(selected ? .white : HHColor.textSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background {
                    if selected {
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(HHColor.primaryGreen)
                            .shadow(color: HHColor.primaryGreen.opacity(0.3), radius: 3, x: 0, y: 2)
                            .matchedGeometryEffect(id: "pill", in: pill)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// "Amounts match!" (green) or "Short by…/Over by…" (red) under custom amounts.
struct MatchBanner: View {
    let draft: NewSplitDraft

    var body: some View {
        let ok = draft.amountsMatch
        return HStack(spacing: 8) {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.system(size: 15))
            Text(draft.matchText)
                .font(.system(size: 13, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundColor(ok ? HHColor.primaryGreen : HHColor.error)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(ok ? HHColor.pillGreenBg : HHColor.errorBg)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .animation(.easeOut(duration: 0.2), value: ok)
    }
}

// MARK: - Photos

extension Image {
    /// Builds an image from photo data, or nil if the data isn't an image.
    init?(photoData: Data?) {
        guard let photoData, let ui = UIImage(data: photoData) else { return nil }
        self.init(uiImage: ui)
    }
}

/// Opens the photo library and hands back the chosen photo as data.
struct PhotoPickerButton<Label: View>: View {
    var onPick: (Data) -> Void
    @ViewBuilder var label: () -> Label
    @State private var item: PhotosPickerItem?

    var body: some View {
        PhotosPicker(selection: $item, matching: .images) {
            label()
        }
        .buttonStyle(.plain)
        .onChange(of: item) { _, newItem in
            guard let newItem else { return }
            Task { @MainActor in
                if let data = try? await newItem.loadTransferable(type: Data.self) {
                    onPick(Self.shrink(data))
                }
                item = nil
            }
        }
    }

    /// Keeps photos small enough to hold in memory comfortably.
    static func shrink(_ data: Data) -> Data {
        guard let image = UIImage(data: data) else { return data }
        let maxSide: CGFloat = 1600
        let longest = max(image.size.width, image.size.height)
        guard longest > maxSide else { return image.jpegData(compressionQuality: 0.85) ?? data }
        let scale = maxSide / longest
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let resized = UIGraphicsImageRenderer(size: size).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        return resized.jpegData(compressionQuality: 0.85) ?? data
    }
}

/// "Add Receipt Photo" card, or the attached photo with View / Remove.
struct ReceiptPickerCard: View {
    @Binding var receipt: Data?
    var onView: () -> Void

    var body: some View {
        Group {
            if let image = Image(photoData: receipt) {
                HStack(spacing: 12) {
                    Button(action: onView) {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 52, height: 52)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("View receipt")
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Receipt attached")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(HHColor.textPrimary)
                        Text("Tap the photo to view")
                            .font(.system(size: 12.5))
                            .foregroundColor(HHColor.textMuted)
                    }
                    Spacer()
                    Button("Remove") { receipt = nil }
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(HHColor.delete)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .hhCardShadow()
            } else {
                PhotoPickerButton(onPick: { receipt = $0 }) {
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(HHColor.pillGreenBgLight)
                            .frame(width: 30, height: 30)
                            .overlay(
                                Image(systemName: "camera")
                                    .font(.system(size: 14))
                                    .foregroundColor(HHColor.primaryGreen)
                            )
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Add Receipt Photo")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(HHColor.textPrimary)
                            Text("Optional \u{00B7} snap or upload the bill")
                                .font(.system(size: 12.5))
                                .foregroundColor(HHColor.textMuted)
                        }
                        Spacer()
                        Image(systemName: "plus")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(HHColor.textFaint)
                    }
                    .padding(.horizontal, 15)
                    .frame(height: 62)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .hhCardShadow()
                    .contentShape(Rectangle())
                }
            }
        }
    }
}

/// Full-size receipt photo with a Done button.
struct ReceiptViewerSheet: View {
    let data: Data?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Receipt")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Button("Done") { dismiss() }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)

            if let image = Image(photoData: data) {
                image
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(16)
                    .accessibilityLabel("Receipt photo")
            } else {
                Spacer()
            }
        }
        .background(Color.black.ignoresSafeArea())
    }
}

// MARK: - Sheet styling

extension View {
    /// Cream background + drag indicator, like the design's bottom sheets.
    func hhSheet(_ detents: Set<PresentationDetent> = [.medium, .large]) -> some View {
        self
            .presentationDetents(detents)
            .presentationDragIndicator(.hidden)
            .presentationBackground(HHColor.background)
            .presentationCornerRadius(28)
    }
}
