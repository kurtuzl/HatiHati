import Foundation

struct SplitItem: Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var icon: String
    var date: Date
    var total: Double
    var note: String = ""
    var people: [Person]

    /// Equal-split app: every person owes an equal share of the total.
    var perPerson: Double {
        people.isEmpty ? 0 : total / Double(people.count)
    }

    var paidCount: Int {
        people.filter { $0.paid }.count
    }

    var allPaid: Bool {
        !people.isEmpty && paidCount == people.count
    }

    var monthKey: String {
        SplitItem.monthFormatter.string(from: date)
    }

    var dayLabel: String {
        SplitItem.dayFormatter.string(from: date)
    }

    static let monthFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f
    }()

    static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f
    }()
}

enum Money {
    static func format(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.groupingSeparator = ","
        let number = formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
        return "\u{20B1}\(number)"
    }
}
