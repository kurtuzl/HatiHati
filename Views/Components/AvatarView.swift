import SwiftUI

struct AvatarView: View {
    let initial: String
    let index: Int
    var size: CGFloat = 34

    var body: some View {
        Circle()
            .fill(SplitStore.avatarColor(for: index))
            .frame(width: size, height: size)
            .overlay(
                Text(initial)
                    .font(.system(size: size * 0.4, weight: .semibold))
                    .foregroundColor(HHColor.avatarText)
            )
    }
}
