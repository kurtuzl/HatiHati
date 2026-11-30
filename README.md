<p align="center">
  <img src=".github/cover.jpg" alt="Hati-Hati: split bills, track who's paid" width="100%">
</p>

# Hati-Hati

An iPhone app for splitting bills with friends and tracking who has paid.

<p>
  <img src="https://img.shields.io/badge/Swift-F05138?style=for-the-badge&logo=swift&logoColor=white" alt="Swift">
  <img src="https://img.shields.io/badge/SwiftUI-0071E3?style=for-the-badge&logo=swift&logoColor=white" alt="SwiftUI">
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=111111" alt="Firebase">
  <img src="https://img.shields.io/badge/iOS_17-000000?style=for-the-badge&logo=apple&logoColor=white" alt="iOS 17">
</p>

## About

Hati-Hati makes it easy to share the cost of a meal, a ride, or any group expense. You enter the total, add the people, and the app works out how much each person owes. You can then mark who has paid, so you always know how much is still left to collect. Your account and splits are saved with Firebase.

## Features

- **Account:** sign up, log in, reset a forgotten password, change your password, and delete your account.
- **Home:** see your share for the month, how much is left to collect, how much has been collected, and your recent splits.
- **New split:** enter the name, icon, and total, then split it **equally** or with **custom** amounts. Custom amounts balance automatically so they always add up to the total.
- **People:** add people to a split, or pick from your saved friends.
- **Receipts and notes:** attach a receipt photo, a note, and the date to each split.
- **Payment tracking:** tap a person to mark them as paid. A progress bar shows how many have paid.
- **History:** search your splits, filter them by status, and sort them by date or amount.
- **Edit split:** change the details, people, or amounts at any time. Paid marks stay for people who remain in the split.
- **Settings:** edit your profile, manage saved friends, choose a currency, and set split reminders.

## Tech Stack

| Part | Tools |
|---|---|
| App | Swift, SwiftUI |
| Login | Firebase Authentication |
| Database | Cloud Firestore |
| Photos | PhotosPicker |

## Getting Started

### Requirements

- A Mac with Xcode 15 or newer
- An iPhone or the iOS Simulator running iOS 17 or newer

### Setup

1. Open `HatiHati.xcodeproj` in Xcode.
2. Wait for Xcode to download the Firebase packages (Swift Package Manager does this automatically).
3. Choose a simulator or a connected iPhone, then press **Run**.

The Firebase settings are in `HatiHatiApp.swift`. To use your own Firebase project, replace them with the values from your Firebase console.

## Project Structure

| Folder or file | Purpose |
|---|---|
| `HatiHatiApp.swift` | Starts the app and connects to Firebase |
| `ContentView.swift` | Moves between the welcome, sign-in, and main screens, and holds the tab bar |
| `Models/` | People, splits, money, and currencies |
| `Store/SplitStore.swift` | Keeps the app data and saves it to Firebase |
| `Views/` | All screens: sign-in, home, new split, history, split details, and settings |
| `Theme.swift` | Colors and fonts |
| `Assets.xcassets/` | App icon and logo |

## Notes

- Reminder settings are saved, but the app does not schedule phone notifications yet.
- Receipt and profile photos are chosen from the photo library.
