import Foundation
import SwiftUI
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

/// Which tab the Sign In screen is showing.
enum AuthMode: Equatable {
    case login, signup
}

enum HistoryStatus: CaseIterable, Hashable {
    case all, pending, done

    var label: String {
        switch self {
        case .all: return "All"
        case .pending: return "In progress"
        case .done: return "Completed"
        }
    }
}

enum HistorySort: CaseIterable, Hashable {
    case newest, oldest, high, low

    var label: String {
        switch self {
        case .newest: return "Newest first"
        case .oldest: return "Oldest first"
        case .high: return "Highest amount"
        case .low: return "Lowest amount"
        }
    }
}

/// A reminder about a split that still has unpaid shares.
struct SplitNotification: Identifiable {
    let id: SplitItem.ID
    let icon: String
    let title: String
    let body: String
    let when: String
    let unread: Bool
}

@MainActor
final class SplitStore: ObservableObject {
    @Published var splits: [SplitItem] = []

    // MARK: - Profile
    @Published var userName: String = ""
    @Published var userEmail: String = ""
    @Published var profilePhoto: Data? = nil
    let memberSince = Date()

    // MARK: - Session (backed by Firebase Auth)
    @Published var isLoggedIn: Bool = false
    @Published var hasSeenWelcome: Bool = false
    @Published var authMode: AuthMode = .signup
    @Published var isDeleteAccountPresented: Bool = false

    // MARK: - Preferences (saved to Firestore)
    @Published var defaultPeopleCount: Int = 4 {
        didSet { persistUserDoc() }
    }
    @Published var currencyCode: String = "PHP" {
        didSet {
            Money.symbol = currency.symbol
            persistUserDoc()
        }
    }
    @Published var remindersOn: Bool = true {
        didSet { persistUserDoc() }
    }
    @Published var weeklySummaryOn: Bool = false {
        didSet { persistUserDoc() }
    }
    @Published var reminderHour: Int = 8 {
        didSet { persistUserDoc() }
    }
    @Published var reminderMinute: Int = 0 {
        didSet { persistUserDoc() }
    }
    @Published var reminderIsPM: Bool = true {
        didSet { persistUserDoc() }
    }

    // MARK: - Friends (saved to Firestore)
    @Published var friends: [String] = [] {
        didSet { persistUserDoc() }
    }
    /// Friend photos, keyed by lowercased name. Kept on-device only:
    /// image data doesn't fit Firestore's document limits (needs Cloud Storage).
    @Published var friendPhotos: [String: Data] = [:]

    // MARK: - Notifications & History filters
    @Published var notificationsRead: Bool = false
    @Published var historyStatus: HistoryStatus = .all
    @Published var historySort: HistorySort = .newest

    static let avatarColors: [Color] = [
        Color(hex: "DCE9DA"), Color(hex: "CFE3D6"), Color(hex: "D9E4F1"),
        Color(hex: "F4DEE3"), Color(hex: "F3E7C9"), Color(hex: "E3DCF1")
    ]

    static func avatarColor(for index: Int) -> Color {
        avatarColors[index % avatarColors.count]
    }

    // MARK: - Firebase plumbing

    /// False in SwiftUI previews, where FirebaseApp.configure() never ran.
    private var firebaseReady: Bool { FirebaseApp.app() != nil }
    /// True while a Firestore snapshot is being copied into local state,
    /// so the didSet persistence hooks don't echo it straight back.
    private var isApplyingRemote = false
    private var authHandle: AuthStateDidChangeListenerHandle?
    private var userListener: ListenerRegistration?
    private var splitsListener: ListenerRegistration?

    init() {
        Money.symbol = currency.symbol

        guard firebaseReady else {
            // Preview / demo mode without Firebase: behave like the old build.
            friends = ["Mark", "John", "Anna", "Bea", "Paolo", "Liza"]
            userName = "Kurt"
            userEmail = "kurt@example.com"
            seedDemoData()
            return
        }

        // Reacts to log in / log out, including a still-valid session from
        // a previous launch (skips Welcome and goes straight to Home).
        authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                guard let self else { return }
                if let user {
                    self.userEmail = user.email ?? self.userEmail
                    self.attachListeners(uid: user.uid)
                    self.isLoggedIn = true
                } else {
                    self.detachListeners()
                    self.resetLocalState()
                    self.isLoggedIn = false
                }
            }
        }
    }

    // MARK: - Firestore sync

    private var userDoc: DocumentReference? {
        guard firebaseReady, let uid = Auth.auth().currentUser?.uid else { return nil }
        return Firestore.firestore().collection("users").document(uid)
    }

    private func attachListeners(uid: String) {
        detachListeners()
        let doc = Firestore.firestore().collection("users").document(uid)

        userListener = doc.addSnapshotListener { [weak self] snapshot, _ in
            Task { @MainActor in
                guard let self, let data = snapshot?.data() else { return }
                self.applyUserDoc(data)
            }
        }

        splitsListener = doc.collection("splits")
            .order(by: "date", descending: true)
            .addSnapshotListener { [weak self] snapshot, _ in
                Task { @MainActor in
                    guard let self, let docs = snapshot?.documents else { return }
                    // Receipts are on-device only, so carry them over by id.
                    let receipts = Dictionary(uniqueKeysWithValues: self.splits.map { ($0.id, $0.receipt) })
                    self.splits = docs.compactMap { Self.splitItem(from: $0) }.map { item in
                        var item = item
                        if item.receipt == nil { item.receipt = receipts[item.id] ?? nil }
                        return item
                    }
                }
            }
    }

    private func detachListeners() {
        userListener?.remove()
        userListener = nil
        splitsListener?.remove()
        splitsListener = nil
    }

    private func resetLocalState() {
        isApplyingRemote = true
        splits = []
        friends = []
        friendPhotos = [:]
        profilePhoto = nil
        userName = ""
        userEmail = ""
        notificationsRead = false
        historyStatus = .all
        historySort = .newest
        isApplyingRemote = false
    }

    private func applyUserDoc(_ data: [String: Any]) {
        isApplyingRemote = true
        if let name = data["name"] as? String { userName = name }
        if let email = data["email"] as? String { userEmail = email }
        if let list = data["friends"] as? [String] { friends = list }
        if let code = data["currencyCode"] as? String { currencyCode = code }
        if let count = (data["defaultPeopleCount"] as? NSNumber)?.intValue { defaultPeopleCount = count }
        if let on = data["remindersOn"] as? Bool { remindersOn = on }
        if let on = data["weeklySummaryOn"] as? Bool { weeklySummaryOn = on }
        if let hour = (data["reminderHour"] as? NSNumber)?.intValue { reminderHour = hour }
        if let minute = (data["reminderMinute"] as? NSNumber)?.intValue { reminderMinute = minute }
        if let pm = data["reminderIsPM"] as? Bool { reminderIsPM = pm }
        isApplyingRemote = false
    }

    /// Saves the profile, preferences and friends list under users/{uid}.
    private func persistUserDoc() {
        guard !isApplyingRemote, let doc = userDoc else { return }
        doc.setData([
            "name": userName,
            "email": userEmail,
            "friends": friends,
            "currencyCode": currencyCode,
            "defaultPeopleCount": defaultPeopleCount,
            "remindersOn": remindersOn,
            "weeklySummaryOn": weeklySummaryOn,
            "reminderHour": reminderHour,
            "reminderMinute": reminderMinute,
            "reminderIsPM": reminderIsPM
        ], merge: true)
    }

    /// Saves one split under users/{uid}/splits/{id}.
    private func persistSplit(_ split: SplitItem) {
        userDoc?.collection("splits").document(split.id.uuidString)
            .setData(Self.splitData(split))
    }

    private static func splitData(_ split: SplitItem) -> [String: Any] {
        [
            "name": split.name,
            "icon": split.icon,
            "date": Timestamp(date: split.date),
            "total": split.total,
            "note": split.note,
            "people": split.people.map { person in
                [
                    "id": person.id.uuidString,
                    "name": person.name,
                    "isYou": person.isYou,
                    "amount": person.amount,
                    "paid": person.paid
                ] as [String: Any]
            }
        ]
    }

    private static func splitItem(from doc: QueryDocumentSnapshot) -> SplitItem? {
        let data = doc.data()
        guard let name = data["name"] as? String,
              let icon = data["icon"] as? String else { return nil }
        let people = (data["people"] as? [[String: Any]] ?? []).map { p in
            Person(
                id: UUID(uuidString: p["id"] as? String ?? "") ?? UUID(),
                name: p["name"] as? String ?? "Friend",
                isYou: p["isYou"] as? Bool ?? false,
                amount: (p["amount"] as? NSNumber)?.doubleValue ?? 0,
                paid: p["paid"] as? Bool ?? false
            )
        }
        return SplitItem(
            id: UUID(uuidString: doc.documentID) ?? UUID(),
            name: name,
            icon: icon,
            date: (data["date"] as? Timestamp)?.dateValue() ?? Date(),
            total: (data["total"] as? NSNumber)?.doubleValue ?? 0,
            note: data["note"] as? String ?? "",
            people: people
        )
    }

    /// Turns a Firebase error into a short, friendly message.
    nonisolated private static func authMessage(_ error: Error) -> String {
        let code = AuthErrorCode(rawValue: (error as NSError).code)
        switch code {
        case .wrongPassword, .invalidCredential:
            return "Incorrect email or password."
        case .userNotFound:
            return "No account found with that email."
        case .emailAlreadyInUse:
            return "That email is already registered. Try logging in."
        case .invalidEmail:
            return "Enter a valid email address."
        case .weakPassword:
            return "Password is too weak. Use at least 6 characters."
        case .networkError:
            return "Network error. Check your connection and try again."
        case .tooManyRequests:
            return "Too many attempts. Please wait a moment and try again."
        case .requiresRecentLogin:
            return "Please log in again before making this change."
        default:
            return error.localizedDescription
        }
    }

    // MARK: - Demo data (seeded into a brand-new account)

    private func daysAgo(_ n: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -n, to: Date()) ?? Date()
    }

    /// Builds a person list. `paid` holds the names who have paid; you always have.
    private func people(_ names: [String], paid: [String], amounts: [Double]) -> [Person] {
        let you = userName.isEmpty ? "Kurt" : userName
        return names.enumerated().map { i, name in
            let actual = name == "Kurt" ? you : name
            return Person(name: actual, isYou: name == "Kurt", amount: amounts[i], paid: name == "Kurt" || paid.contains(name))
        }
    }

    private func even(_ total: Double, _ count: Int) -> [Double] {
        Array(repeating: total / Double(count), count: count)
    }

    private func seedDemoData() {
        splits = [
            SplitItem(name: "Samgyup Night", icon: "🥩", date: daysAgo(0), total: 2396, note: "Unli pork, 4 sets",
                      people: people(["Kurt", "Mark", "John", "Anna"], paid: ["John"], amounts: even(2396, 4))),
            SplitItem(name: "Pizza Night", icon: "🍕", date: daysAgo(1), total: 1200, note: "Dinner after class!",
                      people: people(["Kurt", "Mark", "John", "Anna"], paid: ["Mark"], amounts: even(1200, 4))),
            SplitItem(name: "Grab to BGC", icon: "🚕", date: daysAgo(2), total: 360,
                      people: people(["Kurt", "Bea", "Paolo"], paid: [], amounts: even(360, 3))),
            SplitItem(name: "Milk Tea Break", icon: "🧋", date: daysAgo(2), total: 540,
                      people: people(["Kurt", "Anna", "Bea", "Liza"], paid: ["Anna"], amounts: even(540, 4))),
            SplitItem(name: "Coffee Run", icon: "☕️", date: daysAgo(3), total: 450,
                      people: people(["Kurt", "Mark", "Anna"], paid: ["Mark", "Anna"], amounts: even(450, 3))),
            SplitItem(name: "Netflix Premium", icon: "🎬", date: daysAgo(4), total: 549, note: "Monthly plan \u{2014} 3 profiles",
                      people: people(["Kurt", "Mark", "John"], paid: [], amounts: even(549, 3))),
            SplitItem(name: "Videoke Room", icon: "🎤", date: daysAgo(5), total: 1500, note: "3 hours + drinks",
                      people: people(["Kurt", "Mark", "John", "Anna", "Bea"], paid: ["Mark", "Anna"], amounts: even(1500, 5))),
            SplitItem(name: "Groceries", icon: "🛒", date: daysAgo(6), total: 200, note: "Condo supplies",
                      people: people(["Kurt", "John"], paid: [], amounts: even(200, 2))),
            SplitItem(name: "Condo Electric Bill", icon: "💡", date: daysAgo(7), total: 3280, note: "August Meralco",
                      people: people(["Kurt", "John", "Paolo"], paid: [], amounts: [1093.33, 1093.33, 1093.34])),
            SplitItem(name: "Birthday Dinner", icon: "🎂", date: daysAgo(8), total: 2400, note: "Surprise for Anna",
                      people: people(["Kurt", "Mark", "John", "Anna", "Bea", "Paolo"], paid: [], amounts: even(2400, 6))),
            SplitItem(name: "Snacks", icon: "🍿", date: daysAgo(14), total: 200,
                      people: people(["Kurt", "Mark"], paid: ["Mark"], amounts: even(200, 2))),
            SplitItem(name: "Airport Food", icon: "🛫", date: daysAgo(22), total: 750, note: "Pre-flight merienda",
                      people: people(["Kurt", "John", "Anna"], paid: ["John", "Anna"], amounts: even(750, 3)))
        ]
    }

    // MARK: - Lookups

    var currency: Currency {
        Money.currencies.first { $0.code == currencyCode } ?? Money.currencies[0]
    }

    var recentSplits: [SplitItem] {
        splits.sorted { $0.date > $1.date }
    }

    func split(id: SplitItem.ID) -> SplitItem? {
        splits.first { $0.id == id }
    }

    var reminderTimeLabel: String {
        Self.timeLabel(hour: reminderHour, minute: reminderMinute, isPM: reminderIsPM)
    }

    static func timeLabel(hour: Int, minute: Int, isPM: Bool) -> String {
        "\(hour):\(String(format: "%02d", minute)) \(isPM ? "PM" : "AM")"
    }

    /// Photo for a person: your profile photo, or a saved friend's photo.
    func photo(for name: String, isYou: Bool) -> Data? {
        isYou ? profilePhoto : friendPhotos[name.lowercased()]
    }

    // MARK: - Home summary (matches the "Your Share This Month" card)

    private var thisMonthSplits: [SplitItem] {
        let cal = Calendar.current
        let now = Date()
        return splits.filter { cal.isDate($0.date, equalTo: now, toGranularity: .month) }
    }

    var thisMonthTotal: Double {
        thisMonthSplits.reduce(0) { $0 + $1.total }
    }

    /// What you personally owe across this month's splits.
    var yourShareThisMonth: Double {
        thisMonthSplits.reduce(0) { total, split in
            total + split.people.filter { $0.isYou }.reduce(0) { $0 + $1.amount }
        }
    }

    var thisMonthSplitCount: Int {
        thisMonthSplits.count
    }

    /// Money friends still owe you, across all splits.
    var toCollect: Double {
        splits.flatMap { $0.people }
            .filter { !$0.isYou && !$0.paid }
            .reduce(0) { $0 + $1.amount }
    }

    /// Money friends have already paid you back, across all splits.
    var collected: Double {
        splits.flatMap { $0.people }
            .filter { !$0.isYou && $0.paid }
            .reduce(0) { $0 + $1.amount }
    }

    var activeSplitCount: Int {
        splits.filter { !$0.allPaid }.count
    }

    /// Home list: every split still being paid back, topped up with
    /// recently completed ones so there are at least four, newest first.
    var homeRecentSplits: [SplitItem] {
        let active = splits.filter { !$0.allPaid }
        let completed = splits.filter { $0.allPaid }.sorted { $0.date > $1.date }
        let extra = completed.prefix(max(0, 4 - active.count))
        return (active + extra).sorted { $0.date > $1.date }
    }

    // MARK: - History (search, filter, sort)

    private func matches(_ split: SplitItem, status: HistoryStatus) -> Bool {
        switch status {
        case .all: return true
        case .pending: return !split.allPaid
        case .done: return split.allPaid
        }
    }

    var historyFilterActive: Bool {
        historyStatus != .all || historySort != .newest
    }

    /// Labels for the chips under the search bar.
    var historyFilterChips: [String] {
        var chips: [String] = []
        if historyStatus != .all { chips.append(historyStatus.label) }
        if historySort != .newest { chips.append(historySort.label) }
        return chips
    }

    func historyCount(status: HistoryStatus) -> Int {
        splits.filter { matches($0, status: status) }.count
    }

    /// Sections for History. Sorting by amount shows one list instead of months.
    func historySections(query: String) -> [(title: String, items: [SplitItem])] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        var items = splits.filter { (q.isEmpty || $0.name.lowercased().contains(q)) && matches($0, status: historyStatus) }

        switch historySort {
        case .newest: items.sort { $0.date > $1.date }
        case .oldest: items.sort { $0.date < $1.date }
        case .high: items.sort { $0.total > $1.total }
        case .low: items.sort { $0.total < $1.total }
        }

        if historySort == .high || historySort == .low {
            guard !items.isEmpty else { return [] }
            return [(title: historySort == .high ? "Highest amount first" : "Lowest amount first", items: items)]
        }

        var order: [String] = []
        var buckets: [String: [SplitItem]] = [:]
        for split in items {
            let key = split.monthKey
            if buckets[key] == nil {
                buckets[key] = []
                order.append(key)
            }
            buckets[key]?.append(split)
        }
        return order.map { (title: $0, items: buckets[$0] ?? []) }
    }

    // MARK: - Notifications

    var notifications: [SplitNotification] {
        let cal = Calendar.current
        let waiting = recentSplits.filter { $0.people.contains { !$0.paid } }.prefix(4)
        return waiting.enumerated().map { index, split in
            let owed = split.people.filter { !$0.paid && !$0.isYou }
            let title: String
            if owed.isEmpty {
                title = "Waiting on your share of \(split.name)"
            } else if owed.count == 1 {
                title = "1 person hasn\u{2019}t paid for \(split.name)"
            } else {
                title = "\(owed.count) people haven\u{2019}t paid for \(split.name)"
            }
            let when: String
            if cal.isDateInToday(split.date) {
                when = "Today"
            } else if cal.isDateInYesterday(split.date) {
                when = "Yesterday"
            } else {
                when = split.dayLabel
            }
            return SplitNotification(
                id: split.id,
                icon: split.icon,
                title: title,
                body: "\(Money.format(split.stillToCollect)) still to collect \u{00B7} \(split.dayLabel)",
                when: when,
                unread: !notificationsRead && index < 2
            )
        }
    }

    var hasUnreadNotifications: Bool {
        !notificationsRead && splits.contains { split in split.people.contains { !$0.paid } }
    }

    // MARK: - Splits

    func blankDraft(peopleCount: Int? = nil) -> NewSplitDraft {
        var draft = NewSplitDraft()
        let count = max(1, peopleCount ?? defaultPeopleCount)
        let me = userName.isEmpty ? "You" : userName
        let suggestions = [me] + friends + ["Mark", "John", "Anna", "Bea", "Paolo", "Liza", "Ken"]
        var seen = Set<String>()
        let names = suggestions.filter { seen.insert($0.lowercased()).inserted }
        draft.people = (0..<count).map { i in
            Person(name: i < names.count ? names[i] : "Person \(i + 1)", isYou: i == 0)
        }
        return draft
    }

    /// Fills Edit Split with a saved split. Custom splits start with every amount FIXED.
    func draft(from split: SplitItem) -> NewSplitDraft {
        let equal = split.isEqualSplit
        var draft = NewSplitDraft()
        draft.name = split.name
        draft.icon = split.icon
        draft.iconPicked = true
        draft.totalText = Money.plain(split.total)
        draft.note = split.note
        draft.mode = equal ? .equal : .custom
        draft.date = split.date
        draft.receipt = split.receipt
        draft.people = split.people.map { p in
            var person = p
            person.amountText = Money.plain(p.amount)
            person.locked = !equal
            return person
        }
        return draft
    }

    private func finalPeople(from draft: NewSplitDraft, previous: SplitItem?) -> [Person] {
        draft.people.map { p in
            var person = p
            person.name = p.name.trimmingCharacters(in: .whitespaces).isEmpty ? "Friend" : p.name.trimmingCharacters(in: .whitespaces)
            person.amount = draft.amount(for: p)
            if p.isYou {
                person.paid = true
            } else if let old = previous?.people.first(where: { $0.id == p.id || $0.name == person.name }) {
                person.paid = old.paid
            } else {
                person.paid = false
            }
            person.amountText = ""
            person.locked = false
            return person
        }
    }

    func addSplit(from draft: NewSplitDraft) -> SplitItem {
        let name = draft.name.trimmingCharacters(in: .whitespaces)
        let split = SplitItem(
            name: name.isEmpty ? "Untitled Split" : name,
            icon: draft.icon,
            date: draft.date,
            total: draft.total,
            note: draft.note,
            people: finalPeople(from: draft, previous: nil),
            receipt: draft.receipt
        )
        splits.insert(split, at: 0)
        notificationsRead = false
        persistSplit(split)
        return split
    }

    func updateSplit(id: SplitItem.ID, from draft: NewSplitDraft) {
        guard let index = splits.firstIndex(where: { $0.id == id }) else { return }
        let old = splits[index]
        let name = draft.name.trimmingCharacters(in: .whitespaces)
        splits[index].name = name.isEmpty ? old.name : name
        splits[index].icon = draft.icon
        splits[index].total = draft.total
        splits[index].note = draft.note
        splits[index].date = draft.date
        splits[index].receipt = draft.receipt
        splits[index].people = finalPeople(from: draft, previous: old)
        persistSplit(splits[index])
    }

    func setReceipt(_ data: Data?, for splitID: SplitItem.ID) {
        guard let index = splits.firstIndex(where: { $0.id == splitID }) else { return }
        splits[index].receipt = data
    }

    /// You're the host, so your own share is always paid.
    func togglePaid(splitID: SplitItem.ID, personID: Person.ID) {
        guard let sIdx = splits.firstIndex(where: { $0.id == splitID }) else { return }
        guard let pIdx = splits[sIdx].people.firstIndex(where: { $0.id == personID }) else { return }
        guard !splits[sIdx].people[pIdx].isYou else { return }
        splits[sIdx].people[pIdx].paid.toggle()
        persistSplit(splits[sIdx])
    }

    func deleteSplit(id: SplitItem.ID) {
        splits.removeAll { $0.id == id }
        userDoc?.collection("splits").document(id.uuidString).delete()
    }

    // MARK: - Friends

    /// Adds a friend. Returns an error message if the name is empty or already saved.
    @discardableResult
    func addFriend(_ rawName: String) -> String? {
        let name = rawName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return nil }
        if friends.contains(where: { $0.lowercased() == name.lowercased() }) {
            return "\(name) is already saved."
        }
        friends.append(name)
        return nil
    }

    /// Called when someone new is added to a split: saves them as a friend.
    func rememberFriend(_ rawName: String) {
        let name = rawName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, name.lowercased() != userName.lowercased() else { return }
        addFriend(name)
    }

    func removeFriend(_ name: String) {
        friends.removeAll { $0 == name }
        friendPhotos[name.lowercased()] = nil
    }

    func setFriendPhoto(_ data: Data?, for name: String) {
        friendPhotos[name.lowercased()] = data
    }

    func splitCount(for friend: String) -> Int {
        splits.filter { split in split.people.contains { $0.name.lowercased() == friend.lowercased() } }.count
    }

    // MARK: - Profile

    func updateProfile(name: String, email: String, photo: Data?) {
        let oldName = userName
        let oldEmail = userEmail
        userName = name
        userEmail = email
        profilePhoto = photo
        // Keep your name on your own splits in sync.
        for s in splits.indices {
            for p in splits[s].people.indices where splits[s].people[p].isYou && splits[s].people[p].name == oldName {
                splits[s].people[p].name = name
                persistSplit(splits[s])
            }
        }
        persistUserDoc()
        // Changing the login email needs a verification link from Firebase.
        if firebaseReady, let user = Auth.auth().currentUser,
           !email.isEmpty, email.lowercased() != oldEmail.lowercased() {
            Task { try? await user.sendEmailVerification(beforeUpdatingEmail: email) }
        }
    }

    // MARK: - Session actions (Firebase Auth)

    /// Signs in with Firebase. Returns a user-facing error message, or nil on success.
    func logIn(email: String, password: String) async -> String? {
        guard firebaseReady else {
            userEmail = email
            isLoggedIn = true
            return nil
        }
        do {
            try await Auth.auth().signIn(withEmail: email, password: password)
            return nil
        } catch {
            return Self.authMessage(error)
        }
    }

    /// Creates a Firebase account, saves the profile, and seeds starter splits.
    /// Returns a user-facing error message, or nil on success.
    func signUp(name: String, email: String, password: String) async -> String? {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        let firstName = trimmed.split(separator: " ").first.map(String.init) ?? trimmed

        guard firebaseReady else {
            userName = firstName
            userEmail = email
            isLoggedIn = true
            return nil
        }
        do {
            try await Auth.auth().createUser(withEmail: email, password: password)
            userName = firstName
            userEmail = email
            friends = ["Mark", "John", "Anna", "Bea", "Paolo", "Liza"]
            persistUserDoc()
            // Starter data so Home and History have something to show.
            seedDemoData()
            for split in splits { persistSplit(split) }
            return nil
        } catch {
            return Self.authMessage(error)
        }
    }

    /// Emails a password reset link. Returns an error message, or nil on success.
    func sendPasswordReset(email: String) async -> String? {
        guard firebaseReady else { return nil }
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
            return nil
        } catch {
            return Self.authMessage(error)
        }
    }

    /// Re-checks the current password, then replaces it.
    /// Returns an error message, or nil on success.
    func changePassword(current: String, new: String) async -> String? {
        guard firebaseReady else { return nil }
        guard let user = Auth.auth().currentUser, let email = user.email else {
            return "You need to be logged in to change your password."
        }
        do {
            let credential = EmailAuthProvider.credential(withEmail: email, password: current)
            try await user.reauthenticate(with: credential)
            try await user.updatePassword(to: new)
            return nil
        } catch {
            return Self.authMessage(error)
        }
    }

    func logOut() {
        authMode = .login
        guard firebaseReady else {
            isLoggedIn = false
            return
        }
        // The auth listener clears local state and flips isLoggedIn.
        try? Auth.auth().signOut()
    }

    /// Erases the Firestore data and Firebase account, then returns to Create Account.
    func deleteAccount() {
        isDeleteAccountPresented = false
        authMode = .signup

        guard firebaseReady, let user = Auth.auth().currentUser else {
            resetLocalState()
            isLoggedIn = false
            return
        }
        let uid = user.uid
        detachListeners()
        Task {
            let doc = Firestore.firestore().collection("users").document(uid)
            if let docs = try? await doc.collection("splits").getDocuments().documents {
                for item in docs { try? await item.reference.delete() }
            }
            try? await doc.delete()
            do {
                try await user.delete()
            } catch {
                // Deleting an account needs a recent login; at minimum sign out.
                try? Auth.auth().signOut()
            }
        }
    }
}
