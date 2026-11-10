import Foundation

struct SplitItem: Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var icon: String
    var date: Date
    var total: Double
    var note: String = ""
    var people: [Person]
    /// Optional receipt photo (JPEG/PNG data).
    var receipt: Data? = nil

    /// Average share. For custom splits each person's own `amount` is the real share.
    var perPerson: Double {
        people.isEmpty ? 0 : total / Double(people.count)
    }

    /// True when everyone owes the same amount.
    var isEqualSplit: Bool {
        people.allSatisfy { abs($0.amount - perPerson) < 0.01 }
    }

    var paidCount: Int {
        people.filter { $0.paid }.count
    }

    var allPaid: Bool {
        !people.isEmpty && paidCount == people.count
    }

    /// Money not yet paid by anyone in this split.
    var stillToCollect: Double {
        people.filter { !$0.paid }.reduce(0) { $0 + $1.amount }
    }

    var monthKey: String {
        SplitItem.monthFormatter.string(from: date)
    }

    /// "Sep 10"
    var dayLabel: String {
        SplitItem.dayFormatter.string(from: date)
    }

    /// "Sep 10, 2026"
    var fullDayLabel: String {
        SplitItem.fullDayFormatter.string(from: date)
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

    static let fullDayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f
    }()
}

struct Currency: Identifiable, Hashable {
    let code: String
    let symbol: String
    let name: String
    var id: String { code }
}

enum Money {
    static let currencies: [Currency] = [
        Currency(code: "PHP", symbol: "\u{20B1}", name: "Philippine Peso"),
        Currency(code: "USD", symbol: "$", name: "US Dollar"),
        Currency(code: "EUR", symbol: "\u{20AC}", name: "Euro"),
        Currency(code: "JPY", symbol: "\u{00A5}", name: "Japanese Yen"),
        Currency(code: "SGD", symbol: "S$", name: "Singapore Dollar")
    ]

    /// Symbol for the currency picked in Settings. `SplitStore` keeps this in sync.
    static var symbol: String = "\u{20B1}"

    static func format(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.groupingSeparator = ","
        let number = formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
        return "\(symbol)\(number)"
    }

    /// Reads a typed amount like "1,200.50" (ignores anything that isn't a digit or dot).
    static func parse(_ text: String) -> Double {
        Double(text.filter { "0123456789.".contains($0) }) ?? 0
    }

    /// Plain number for an input box: "300" or "1093.33".
    static func plain(_ value: Double) -> String {
        let rounded = (value * 100).rounded() / 100
        return rounded == rounded.rounded() ? String(Int(rounded)) : String(format: "%.2f", rounded)
    }
}
