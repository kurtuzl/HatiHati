import SwiftUI

/// Round avatar: a photo when there is one, otherwise the person's initial on a soft color.
struct AvatarView: View {
    let initial: String
    let index: Int
    var size: CGFloat = 34
    var photo: Data? = nil

    var body: some View {
        Group {
            if let image = Image(photoData: photo) {
                image
                    .resizable()
                    .scaledToFill()
            } else {
                SplitStore.avatarColor(for: index)
                    .overlay(
                        Text(initial)
                            .font(.system(size: size * 0.4, weight: .semibold))
                            .foregroundColor(HHColor.avatarText)
                    )
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}
