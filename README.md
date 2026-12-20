# Jidka Jannada iOS

Native iOS (Swift / SwiftUI) version of Jidka Jannada: Quran reading, protected audio, prayer tools and Qibla.

Status: bootstrap. The Xcode project has not been created yet.

## Requirements

- macOS with Xcode 16 or newer
- iOS 17+ deployment target (iPhone and iPad)

## Setup (planned)

1. Clone: `git clone https://github.com/Macneyste/Jidka-Jannada-ios.git`
2. Open `JidkaJannada.xcodeproj` in Xcode.
3. Select the `JidkaJannada` scheme and an iPhone simulator.

## Verification (planned)

```
xcodebuild test -project JidkaJannada.xcodeproj -scheme JidkaJannada \
  -destination 'platform=iOS Simulator,name=<installed simulator>' \
  CODE_SIGNING_ALLOWED=NO
```

These commands will be confirmed once the project exists.

## Notes

- Signing is configured locally and is never committed.
- See `AGENTS.md` for repository rules and `docs/PARITY.md` (to come) for Android parity tracking.
