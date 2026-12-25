<p align="center">
  <img src="Habitrue/Assets.xcassets/AppIcon.appiconset/AlpineIcon.png" width="104" alt="Habitrue Alpine icon">
</p>

<h1 align="center">Habitrue for iOS</h1>

<p align="center">
  <em>Small habits. Steady progress.</em><br>
  A SwiftUI habit tracker for daily routines, location reminders and streaks.
</p>

<p align="center">
  <a href="https://habitrue-showcase.onrender.com/"><strong>Try the interactive preview ↗</strong></a> ·
  <a href="https://github.com/Vivek-Aajara/habitrue-showcase">Web source</a> ·
  <a href="SETUP.md">Xcode setup</a>
</p>

## Try a habit

Open [Today in your browser](https://habitrue-showcase.onrender.com/#home) and check off **Read 10 pages**. Vivek’s reading streak advances from 20 to 21 days. Open [Badges](https://habitrue-showcase.onrender.com/#achievements) to see the **21-Day Sprint** unlock, then compare daily progress in the [calendar](https://habitrue-showcase.onrender.com/#calendar).

The web preview recreates the iOS interface with sample data. You can explore it without Xcode or an account. Authentication, location and reminders are simulated in the browser.

## Inside the iPhone app

| Feature | How it works |
| --- | --- |
| Daily routines | Give each habit a purpose, color, icon and frequency. Check in on Today and undo a tap if needed. |
| Location anchors | Link a habit to a place and set a 50–500 m radius. Nearby unfinished habits move up the list. Arrival reminders are optional. |
| Statistics | Review weekly completion, the last seven days and a monthly heatmap. Select a day to see its completion rate. |
| Achievements | Earn XP and unlock badges for milestones such as a full day or a 21-day streak. |
| Home Screen widget | See today’s progress and streak. The medium widget adds weekly progress. Tap either size to open Statistics. |
| Accounts | Sign in with email or Google through Firebase Authentication. Core Data stores local records and Firestore handles sync. |

## Run in Xcode

You’ll need Xcode 26 or later, an iOS 18.2+ simulator or device, and a Firebase project.

```sh
git clone https://github.com/Vivek-Aajara/HabitrueiOS.git
cd HabitrueiOS
open Habitrue.xcodeproj
```

1. Enable Email/Password and Google in Firebase Authentication. Register the iOS bundle ID and put your own `GoogleService-Info.plist` beside the Xcode project. Keep it out of Git.
2. Let Swift packages resolve. Check the signing team and shared App Group for **Habitrue** and **HabitrueWidget**.
3. Run the **Habitrue** scheme. Select **Try demo** for six habits and 60 days of sample activity. Demo changes stay in memory and leave your account and widget untouched.

See [SETUP.md](SETUP.md) for bundle identifiers, URL schemes, App Groups, permissions and device checks.

## Project map

- [Habitrue](Habitrue/) contains the SwiftUI screens, models, repositories and services.
- [Demo](Habitrue/Demo/) holds the sample history and isolated demo session.
- [HabitrueWidget](HabitrueWidget/) renders the small and medium WidgetKit views.
- [StatsSnapshot.swift](Shared/StatsSnapshot.swift) shares aggregate progress with the widget.

## Verify the widget route

The [web widget](https://habitrue-showcase.onrender.com/#widget) opens the preview’s Statistics screen. To test the native deep link, install Habitrue on a running simulator and run the following command.

```sh
xcrun simctl openurl booted 'habitrue://stats'
```

The app opens Statistics, asking you to sign in first if necessary. For a simulator build and checks of the demo history and location calculations, run `sh Config/check-mac.sh` on macOS after configuring Firebase.
