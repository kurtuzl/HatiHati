import Foundation

struct Person: Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var isYou: Bool = false
    var amount: Double = 0
    var paid: Bool = false

    var displayName: String {
        isYou ? "\(name) (You)" : name
    }

    var initial: String {
        String((name.first ?? "?")).uppercased()
    }
}
