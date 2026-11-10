# Hati-Hati — Swift/SwiftUI build

Native iOS version of the Hati-Hati design. Everything runs in memory
(no server, nothing saved between launches); demo data seeds on launch.

## Screens
- **Welcome** — sample bill card, Create Account / I already have an account
- **Log In / Create Account** — sliding tab pill and animated fields; email
  check, password strength, confirm match; **Forgot Password** sheet
- **Home** — "Your Share This Month", To collect (opens History filtered to
  unpaid) / Collected, Recent Splits (scrolls in its card), New Split; bell
  with unread dot opens **Notifications**
- **New Split** — Details (icon, name, total, **Equal or Custom**, people) →
  Add People (editable names, custom amounts with FIXED/AUTO auto-balancing,
  "Split evenly", saved-friend shortcuts) → Review (date picker, note,
  receipt photo) → Saved
- **History** — search, **Filter & Sort** sheet (status + newest/oldest/
  highest/lowest), filter chips with Clear
- **Split Details** — Payment Tracking bar, tap to mark paid (you're the
  host, always paid), receipt photo (attach / view full), note, **Edit** and
  Delete
- **Edit Split** — name, icon, total, Equal/Custom, members and amounts, note,
  date, receipt; paid ticks are kept for people who stay
- **Settings** — Profile, Saved Friends, Currency, Default People, Split
  Reminders, Weekly Summary, Reminder Time, Terms of Service, Privacy Policy,
  About Hati-Hati, Version, Change Password, Log Out, Delete Account (type
  DELETE to confirm)
- **Profile** — photo, stats, name/email with validation, Save / Discard
- **Saved Friends** — add, remove, add a photo per friend
- **Change Password** — strength meter, rules from the design, done state
- **About** — logo, description, version, credits

## Notes
- Sign-in, password changes and reset emails are simulated (no backend).
- Reminder settings are saved in the app but no system notifications are
  scheduled.
- Receipt and profile photos come from the photo library (PhotosPicker).

## Project
Open `HatiHati.xcodeproj` in Xcode 15+. Single target, SwiftUI, iOS 17
deployment target, no third-party dependencies.

- `Models/` — `Person`, `SplitItem`, `NewSplitDraft` (custom-amount
  balancing), `Money` + currencies
- `Store/` — `SplitStore`, the single in-memory source of truth
- `Views/` — `Auth/` (Welcome, Sign In), `NewSplit/` (flow, members editor,
  sheets), `Settings/` (Profile, Saved Friends, Change Password, About),
  `Sheets/` (date, currency, reminder time, legal, forgot password, history
  filter), `Components/` (shared pieces), plus Home, History, Split Details,
  Edit Split, Notifications and Settings
- `ContentView.swift` — `RootView` (Welcome → Sign In → tabs) and the tab bar
- `Assets.xcassets/HatiHatiLogo` — logo used on the About screen
