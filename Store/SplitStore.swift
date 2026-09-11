import Foundation
import SwiftUI

@MainActor
final class SplitStore: ObservableObject {
    @Published var splits: [SplitItem] = []
    @Published var userName: String = "Kurt"

    static let avatarColors: [Color] = [
        Color(hex: "DCE9DA"), Color(hex: "CFE3D6"), Color(hex: "D9E4F1"),
        Color(hex: "F4DEE3"), Color(hex: "F3E7C9"), Color(hex: "E3DCF1")
    ]

    static func avatarColor(for index: Int) -> Color {
        avatarColors[index % avatarColors.count]
    }

    init() {
        seedDemoData()
    }

    private func daysAgo(_ n: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -n, to: Date()) ?? Date()
    }

    private func seedDemoData() {
        splits = [
            SplitItem(
                name: "Pizza Night", icon: "🍕", date: daysAgo(1), total: 1200,
                note: "Dinner after class!",
                people: [
                    Person(name: "Kurt", isYou: true, amount: 300, paid: true),
                    Person(name: "Mark", amount: 300, paid: true),
                    Person(name: "John", amount: 300, paid: false),
                    Person(name: "Anna", amount: 300, paid: false)
                ]
            ),
            SplitItem(
                name: "Coffee Run", icon: "☕️", date: daysAgo(3), total: 450,
                people: [
                    Person(name: "Kurt", isYou: true, amount: 150, paid: true),
                    Person(name: "Mark", amount: 150, paid: true),
                    Person(name: "Anna", amount: 150, paid: true)
                ]
            ),
            SplitItem(
                name: "Groceries", icon: "🛒", date: daysAgo(6), total: 200,
                note: "Condo supplies",
                people: [
                    Person(name: "Kurt", isYou: true, amount: 100, paid: true),
                    Person(name: "John", amount: 100, paid: false)
                ]
            ),
            SplitItem(
                name: "Birthday Dinner", icon: "🎂", date: daysAgo(8), total: 2400,
                note: "Surprise for Anna",
                people: [
                    Person(name: "Kurt", isYou: true, amount: 400, paid: false),
                    Person(name: "Mark", amount: 400, paid: false),
                    Person(name: "John", amount: 400, paid: false),
                    Person(name: "Anna", amount: 400, paid: false),
                    Person(name: "Bea", amount: 400, paid: false),
                    Person(name: "Paolo", amount: 400, paid: false)
                ]
            ),
            SplitItem(
                name: "Snacks", icon: "🍿", date: daysAgo(35), total: 200,
                people: [
                    Person(name: "Kurt", isYou: true, amount: 100, paid: true),
                    Person(name: "Mark", amount: 100, paid: true)
                ]
            ),
            SplitItem(
                name: "Airport Food", icon: "🛫", date: daysAgo(43), total: 750,
                note: "Pre-flight merienda",
                people: [
                    Person(name: "Kurt", isYou: true, amount: 250, paid: true),
                    Person(name: "John", amount: 250, paid: true),
                    Person(name: "Anna", amount: 250, paid: true)
                ]
            )
        ]
    }

    var recentSplits: [SplitItem] {
        splits.sorted { $0.date > $1.date }
    }

    var thisMonthTotal: Double {
        let cal = Calendar.current
        let now = Date()
        return splits
            .filter { cal.isDate($0.date, equalTo: now, toGranularity: .month) }
            .reduce(0) { $0 + $1.total }
    }

    var splitsByMonth: [(month: String, items: [SplitItem])] {
        var order: [String] = []
        var buckets: [String: [SplitItem]] = [:]
        for split in recentSplits {
            let key = split.monthKey
            if buckets[key] == nil {
                buckets[key] = []
                order.append(key)
            }
            buckets[key]?.append(split)
        }
        return order.map { (month: $0, items: buckets[$0] ?? []) }
    }

    func splits(matching query: String) -> [(month: String, items: [SplitItem])] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return splitsByMonth }
        var order: [String] = []
        var buckets: [String: [SplitItem]] = [:]
        for split in recentSplits where split.name.lowercased().contains(q) {
            let key = split.monthKey
            if buckets[key] == nil {
                buckets[key] = []
                order.append(key)
            }
            buckets[key]?.append(split)
        }
        return order.map { (month: $0, items: buckets[$0] ?? []) }
    }

    func addSplit(from draft: NewSplitDraft) -> SplitItem {
        let each = draft.perPerson
        let people = draft.people.map { p -> Person in
            var person = p
            person.amount = each
            person.paid = false
            return person
        }
        let split = SplitItem(
            name: draft.name.isEmpty ? "Untitled Split" : draft.name,
            icon: draft.icon,
            date: Date(),
            total: draft.total,
            note: draft.note,
            people: people
        )
        splits.insert(split, at: 0)
        return split
    }

    func togglePaid(splitID: SplitItem.ID, personID: Person.ID) {
        guard let sIdx = splits.firstIndex(where: { $0.id == splitID }) else { return }
        guard let pIdx = splits[sIdx].people.firstIndex(where: { $0.id == personID }) else { return }
        splits[sIdx].people[pIdx].paid.toggle()
    }

    func deleteSplit(id: SplitItem.ID) {
        splits.removeAll { $0.id == id }
    }

    func blankDraft(defaultPeopleCount: Int = 4) -> NewSplitDraft {
        var draft = NewSplitDraft()
        let names = [userName, "Mark", "John", "Anna", "Bea", "Paolo", "Liza", "Ken"]
        draft.people = (0..<defaultPeopleCount).map { i in
            Person(name: i < names.count ? names[i] : "Person \(i + 1)", isYou: i == 0)
        }
        return draft
    }
}
