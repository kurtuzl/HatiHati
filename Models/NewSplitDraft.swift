import Foundation

/// This build only implements the "Equal" split type from the design —
/// everyone pays the same share. The "Custom" per-person amount mode
/// from the source design is out of scope for this pass.
struct NewSplitDraft {
    var name: String = ""
    var icon: String = "🧾"
    var totalText: String = ""
    var people: [Person] = []
    var note: String = ""

    var total: Double {
        Double(totalText.filter { "0123456789.".contains($0) }) ?? 0
    }

    var perPerson: Double {
        people.isEmpty ? 0 : total / Double(people.count)
    }

    var isDetailsStepValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && total > 0
    }

    var isPeopleStepValid: Bool {
        !people.isEmpty
    }

    static func iconFor(name: String) -> String {
        let n = name.lowercased()
        let map: [(String, String)] = [
            ("pizza", "🍕"), ("coffee", "☕️"), ("cafe", "☕️"), ("cake", "🎂"),
            ("birthday", "🎂"), ("grocer", "🛒"), ("market", "🛒"), ("dinner", "🍽"),
            ("lunch", "🍜"), ("snack", "🍿"), ("beer", "🍺"), ("drink", "🍹"),
            ("flight", "🛫"), ("airport", "🛫"), ("trip", "🧳"), ("gas", "⛽️"),
            ("grab", "🚕"), ("taxi", "🚕"), ("movie", "🎬"), ("rent", "🏠")
        ]
        for (key, emoji) in map where n.contains(key) { return emoji }
        return "🧾"
    }

    static let iconChoices = ["🧾", "🍕", "☕️", "🍽", "🍜", "🎂", "🛒", "🍿", "🍺", "🍹", "🛫", "🧳", "⛽️", "🚕", "🎬", "🏠", "🎮", "🎁", "🍔", "🍣", "🏖", "🎉", "📚", "💊"]
}
