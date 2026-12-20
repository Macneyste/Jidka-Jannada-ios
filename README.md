# Jidka Jannada iOS

Native iOS (Swift / SwiftUI) version of Jidka Jannada, with a Somali interface.

Status: in development, not released. What works offline today:

- Quran: Tanzil Uthmani text, 604-page Madinah Mushaf, surah and juz index, search, last read, bookmark, font size and dark page.
- Prayer: offline prayer times for 15 cities or the device location (asked only on request), five calculation methods, manual times, next prayer countdown, Hijri date and local reminders.
- Qibla bearing and compass.
- Tasbeeh with history and streaks, adhkar, duas and the 99 Names.
- Activity (time spent in the app and per area) and the Daily Journey (check-in streak, daily tasks, memorised verses and rewards), kept on the device only.
- About screen with privacy, sources and the bundled licence texts.

Protected audio is blocked until the server supports Apple App Attest. See `docs/PARITY.md` for the Android parity checklist and blockers.

## Requirements

- macOS with Xcode 16 or newer
- iOS 17+ deployment target (iPhone and iPad)

## Setup

1. Clone: `git clone https://github.com/Macneyste/Jidka-Jannada-ios.git`
2. Open `JidkaJannada.xcodeproj` in Xcode.
3. Select the shared `JidkaJannada` scheme and an iPhone simulator, then run.
4. To run on a device, choose your own team under Signing & Capabilities. Do not commit signing changes.

## Verification

The `JidkaJannada` scheme runs both test targets: `JidkaJannadaTests` (unit) and `JidkaJannadaUITests` (UI).

```
xcrun simctl list devices available
xcodebuild test -project JidkaJannada.xcodeproj -scheme JidkaJannada \
  -destination 'platform=iOS Simulator,name=<installed iPhone simulator>' \
  CODE_SIGNING_ALLOWED=NO
```

CI (`.github/workflows/ios.yml`) runs the same command on a macOS runner for every push to `main` and every pull request, using the newest installed iPhone simulator. It has read-only repository permissions. Pushes that only change Markdown or `docs/` skip CI.

UI tests launch the app with `-ui-testing`, which uses throw-away settings.

## See the app without a Mac or an iPhone

The "App tour" workflow (`.github/workflows/tour.yml`) runs the app on an iPhone simulator, takes a screenshot of each main screen in light and dark mode, and records a video of the walk-through. To use it:

1. Open the repository's **Actions** tab and choose **App tour (screenshots and video)**.
2. Press **Run workflow** on the `main` branch.
3. When the run finishes, download the `jidka-jannada-tour` artifact from the run page. It is kept for 14 days.

The tour is the `ScreenshotTour` UI test. Normal test runs skip it. Simulator screenshots are not physical-device results.

## Content and licences

Quran text, fonts, adhkar and duas come from openly licensed sources. See `LICENSES.md`.

## Notes

- Signing is configured locally and is never committed.
- See `AGENTS.md` for repository rules.
