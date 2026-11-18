import Foundation

enum SplitMode: Hashable {
    case equal, custom
}

/// Everything being typed in New Split or Edit Split before it's saved.
struct NewSplitDraft {
    var name: String = ""
    var icon: String = "🧾"
    /// True once the user picks an icon themselves; until then it follows the name.
    var iconPicked: Bool = false
    var totalText: String = ""
    var people: [Person] = []
    var note: String = ""
    var mode: SplitMode = .equal
    var date: Date = Date()
    var receipt: Data? = nil

    var total: Double {
        Money.parse(totalText)
    }

    var perPerson: Double {
        people.isEmpty ? 0 : total / Double(people.count)
    }

    var customSum: Double {
        people.reduce(0) { $0 + Money.parse($1.amountText) }
    }

    var amountsMatch: Bool {
        total > 0 && abs(customSum - total) < 0.01
    }

    var hasLocked: Bool {
        people.contains { $0.locked }
    }

    var isDetailsStepValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && total > 0
    }

    var isPeopleStepValid: Bool {
        people.count >= 2 && (mode == .equal || amountsMatch)
    }

    /// What this person owes with the current split type.
    func amount(for person: Person) -> Double {
        mode == .equal ? perPerson : Money.parse(person.amountText)
    }

    /// "Amounts match!", or how far off the custom amounts are.
    var matchText: String {
        if amountsMatch { return "Amounts match!" }
        if customSum > total {
            return "Over by \(Money.format(customSum - total)) \u{00B7} lower a fixed amount"
        }
        return "Short by \(Money.format(total - customSum)) \u{00B7} unlock someone to auto-fill"
    }

    // MARK: - Editing helpers (each one keeps custom amounts balanced)

    mutating func setMode(_ newMode: SplitMode) {
        mode = newMode
        if newMode == .custom {
            for i in people.indices { people[i].locked = false }
        }
        rebalance()
    }

    mutating func setAmount(_ text: String, for id: Person.ID) {
        guard let i = people.firstIndex(where: { $0.id == id }) else { return }
        people[i].amountText = text
        people[i].locked = !text.trimmingCharacters(in: .whitespaces).isEmpty
        rebalance()
    }

    mutating func addPerson(named name: String) {
        people.append(Person(name: name))
        rebalance()
    }

    mutating func removePerson(id: Person.ID) {
        people.removeAll { $0.id == id && !$0.isYou }
        rebalance()
    }

    /// Clears every FIXED amount so everyone shares the total evenly again.
    mutating func splitEvenly() {
        for i in people.indices { people[i].locked = false }
        rebalance()
    }

    /// Custom mode: whatever the fixed amounts don't cover is shared by everyone
    /// who isn't fixed. The last person absorbs any leftover centavo.
    mutating func rebalance() {
        guard mode == .custom else { return }
        let fixedTotal = people.filter { $0.locked }.reduce(0) { $0 + Money.parse($1.amountText) }
        let open = people.indices.filter { !people[$0].locked }
        guard !open.isEmpty else { return }
        let remainingCents = max(0, Int(((total - fixedTotal) * 100).rounded()))
        let each = remainingCents / open.count
        for (k, i) in open.enumerated() {
            let cents = k == open.count - 1 ? remainingCents - each * (open.count - 1) : each
            people[i].amountText = total > 0 ? Money.plain(Double(cents) / 100) : ""
        }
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

    static let iconChoices = ["🧾", "🍕", "🍔", "🍜", "🍽", "🍣", "☕️", "🧋", "🍺", "🍹", "🎂", "🍿", "🛒", "🏠", "⛽️", "🚕", "✈️", "🏖", "🎬", "🎤", "🎮", "💊", "🎁", "💡"]
}
