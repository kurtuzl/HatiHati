# Hati-Hati — Swift/SwiftUI build (partial scope)

Native iOS rewrite of the Hati-Hati design, scoped down per request to a
working core flow rather than the full design:

## Included (functional)
- **Home** — greeting, this-month total, recent splits, "New Split"
- **New Split flow — Equal split only** (the design's "Custom" per-person
  amount mode is not implemented): Details → Add People → Review → Saved
- **History** — search + splits grouped by month
- **Split Details** — breakdown, tap-to-toggle paid/pending per person,
  delete (with confirmation)

## Not included (out of scope for this pass)
- Sign In / Create Account / Forgot Password — app opens straight into Home,
  no auth, no persistence between launches (in-memory only)
- Custom (per-person) split amounts
- Edit Split screen
- Settings / Profile / About screens
- Notifications

## Project
Open `HatiHati.xcodeproj` in Xcode 15+. Single target, SwiftUI, iOS 17
deployment target, no third-party dependencies. Demo data seeds on launch
(`SplitStore.swift`) so History/Details have something to show immediately.

Source is organized as:
- `Models/` — `Person`, `SplitItem`, `NewSplitDraft`, `Money` formatter
- `Store/` — `SplitStore`, the single in-memory source of truth
- `Views/` — screens, with `NewSplit/` holding the 4-step flow and
  `Components/` holding shared pieces (avatar, step indicator, split row)
