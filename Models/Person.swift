import Foundation

struct Person: Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var isYou: Bool = false
    var amount: Double = 0
    var paid: Bool = false

    /// New/Edit Split only: what's typed in this person's custom amount box.
    var amountText: String = ""
    /// New/Edit Split only: true once the user types an amount (shown as FIXED).
    /// Everyone not fixed shares the rest automatically (shown as AUTO).
    var locked: Bool = false

    var displayName: String {
        isYou ? "\(name) (You)" : name
    }

    var initial: String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return String(trimmed.first ?? "?").uppercased()
    }
}
