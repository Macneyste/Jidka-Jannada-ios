# Android parity checklist

Reference: the public Android repository `Macneyste/jidkaJannada` (branch `main`, read only).
Status values: **Done** (implemented and covered by tests that passed in CI), **Implemented, CI pending**, **Partial**, **Pending**, **Blocked**.
Simulator and CI results are not physical-device results. No item has been checked on a physical device yet.

## App shell

| Area | Android evidence | iOS implementation | Tests | Status / blockers |
|---|---|---|---|---|
| Five tabs: Hoyga, Salaad, Quraan, Dua, Magacyada Alle | `navigation/AppNav.kt` | `App/AppTab.swift`, `App/RootView.swift` | `AppShellTests`, `LaunchUITests` | Done |
| Green, cream and gold palette, light and dark | `core/ui/theme/Color.kt` | `Core/Theme/Palette.swift` | `AppShellTests` | Done |
| Amiri and Amiri Quran fonts | `res/font/`, `LICENSES.md` | `Core/Theme/AppFonts.swift` | `AppFontsTests` | Done. `sura_names.ttf` not copied: its licence is not documented |
| Home dashboard: prayer card, one row with the Adkaar, Qibla, Tasbeeh, Dua and Taariikh tiles, engagement card, continue reading and a hint when reminders are off, in Android order | `feature/home/HomeScreen.kt` | `Features/Home/HomeView.swift`, `PrayerHeroCard.swift` | `HomeCardTests`, `HomeUITests` | Done |
| About: app text, privacy, sources, version and copyright | `feature/more/MoreScreens.kt` (`AboutScreen`) | `Features/About/`, info button on Home | `AboutTests`, `HomeUITests` | Done. Privacy text describes iOS: location only on request, place names from Apple instead of Google. Full OFL, Apache 2.0 and MIT texts are bundled and shown in the app |
| Dark mode for the whole app | `DrawerMenu.kt` (`menu_dark`), `SettingsStore.setDarkMode` | `AppSettings.appearance`, switch in the drawer, picker in Settings | `DrawerTests`, `DrawerUITests` | Done in CI. Same `dark_mode` key. iOS adds "Sida telefoonka" (follow the phone) as the default; Android starts light |
| Menu: share, email, report, suggest, rate, invite, privacy, website, Android apps | `DrawerMenu.kt` | `Features/Drawer/AppLinks.swift`, `DrawerView.swift` | `DrawerTests`, `DrawerUITests` | Done in CI. Share and invite send the public site instead of the Play Store page. Rating uses the system review prompt, which Apple may choose not to show; an App Store link follows once the app exists. App Review guideline 2.3.10 may object to the Google Play link on iOS |
| Add prayer times to the calendar | `DrawerMenu.kt` (`menu_calendar`) | `Features/Calendar/` (EventKit, write-only access) | `PrayerCalendarTests`, `DrawerUITests` | Done in CI. Android opens one event in Google Calendar; iOS adds today's remaining prayers or seven days to the iPhone calendar. Permission is asked only when the add button is tapped. Saving needs a physical-device check |
| Mosque near me | `DrawerMenu.kt` (`menu_mosque`, opens the maps app) | `Features/Mosques/` (MapKit search, map and list) | `MosqueSearchTests`, `DrawerUITests` | Done in CI. Searches around the chosen place; device location is asked only from the location page. Needs internet, which the privacy text now mentions |
| Drawer menu: location, volume, settings, about, version | `feature/more/DrawerMenu.kt`, `feature/settings/SettingsScreen.kt` | `Features/Drawer/`, `Features/Settings/`, `Features/Location/LocationView.swift` | `DrawerTests`, `DrawerUITests`, `HomeUITests` | Done in CI. The header is drawn in code; the logo artwork waits for the owner's approved icon. iOS shows the volume slider only on a device, and apps cannot change the notification volume. Counting vibration is on by default on iOS (off on Android); there are no tap sounds, so no sound switch |
| Language choice: Somali, English, French, Arabic | `core/locale/`, `values-*/strings.xml`, `DrawerMenu.kt` (`LanguageDialog`) | `Core/Localization/L10n.swift`, `Resources/Localization/App.xcstrings`, `LanguageView.swift` in the menu and Settings | `LocalizationTests`, `DrawerUITests` | Done in CI. Translations are copied from Android unchanged. New iOS texts without an Android counterpart stay in Somali and are listed in [TRANSLATIONS.md](TRANSLATIONS.md). Somali is the default; Android starts in English and asks at first launch. Arabic uses the right-to-left layout with Western digits. A language set in the iPhone settings wins, as on Android |
| App icon | `design/icon/icon.svg`, `play-store/graphics/icon-512.png` | Empty `AppIcon` set | – | Pending: needs a 1024×1024 PNG approved by the owner |

## Look of the Android app (video of 2026-12-21)

All artwork is drawn in code from the Android drawing code; no Android image file is copied.

| Area | Android evidence | iOS implementation | Tests | Status / blockers |
|---|---|---|---|---|
| Green and gold tab bar | `navigation/PremiumNavBar.kt` | `Core/Theme/AppBars.swift` | `AppShellTests` | Done. iOS keeps the native tab bar, so the active tab is shown in mint green without the gold-edged pill |
| Home prayer card: sun, mosque, gold current prayer, live seconds, today's five times | `HomeScreen.kt` (`HeroCard`) | `Features/Home/PrayerHeroCard.swift` | `HomeCardTests`, `HomeUITests` | Done |
| Quran index: mosque header with arch and lantern, gold star numbers, continue card with Quran stand | `QuranListScreen.kt`, `QuranHomeDecor.kt`, `MosqueSilhouette.kt`, `ListenDecor.kt` | `QuranListView.swift`, `QuranDecor.swift`, `Core/Theme/MosqueShape.swift` | `QuranDecorTests`, `QuranUITests` | Done. Dark green in light and dark mode, as on Android |
| Quran "Dhageyso" button | `QuranListScreen.kt` (`ListenPill`) | `ListenSheet.swift` | `QuranUITests` | Done. Opens a Somali note that listening is not available on iPhone yet. Nothing is played: protected audio is blocked (see below) and there is no public fallback |
| Dua: 18 tiles, search, cream cards, centred Arabic | `DuaScreens.kt` | `DuaViews.swift`, `Core/Theme/SearchBox.swift` | `DuaTests`, `DuaUITests` | Done. Tile symbols are SF Symbols, not the Android drawables. iOS follows Dynamic Type instead of the S–XL buttons; the English switch is not copied (English can be chosen in the language menu) |
| Names: rows with a speaker, "Bilow barashada", green card, "Ku celcelis" (three times, then the next name), list goes round | `NamesScreen.kt`, `Names.kt` | `NamesView.swift`, `NamesData.firstToLearn` | `NamesTests`, `NamesUITests` | Done. A name is read aloud when its card opens, except while VoiceOver runs |
| Names "Dhagayso dhammaan" / "Jooji" | `NamesScreen.kt`, `NamesPlayer.kt`, `res/raw/names_all.ogg` | `NameSpeech.swift` | `NameSpeechTests`, `NamesUITests` | Done. Android plays one recording of all names; iOS reads the names one after another with the Arabic voice, marks and follows the current row, and stops on another tab or when the app closes. The recording could be used once converted, because iOS cannot play Ogg |
| Tasbeeh: bead string and wheel, glass jars with dropping beads, growing tree, completion card | `feature/tasbeeh/components/` | `TasbeehArt.swift`, `GrowingTree.swift`, `TasbeehView.swift` | `TasbeehArtTests`, `TasbeehUITests` | Done. The tree follows the same rules with another random sequence, so its shape differs |
| Adhkar: period chips, tap anywhere on the page, round counter with ring | `AdhkarScreen.kt` | `AdhkarView.swift` | `AdhkarUITests` | Implemented, CI pending (page tap fixed in [c342f4c](https://github.com/Macneyste/Jidka-Jannada-ios/commit/c342f4cf537213e8c7fa912cc506243aa40c235a)) |
| History: gold challenge chips, rounded 10-point bar, 7-day chart | `HistoryScreen.kt` | `HistoryView.swift`, `Core/Theme/BarProgressStyle.swift` | `HistoryViewTests`, `HistoryStatsTests` | Done |

## Quran

| Area | Android evidence | iOS implementation | Tests | Status / blockers |
|---|---|---|---|---|
| Offline Tanzil Uthmani text, 114 surahs, 6236 verses | `assets/quran.json`, `QuranRepository.kt` | Same file, `Features/Quran/Data/` | `QuranDataTests` | Done |
| Madinah Mushaf, 604 pages | `assets/quran_pages.txt`, `QuranPages.kt` | Same file, `QuranPages.swift` | `QuranDataTests` (page 293, every verse once, last page) | Done |
| Juz table and lookup | `Juz.kt` | `Juz` in `QuranPages.swift` | `QuranDataTests` | Done |
| Bismillah header except surahs 1 and 9 | `ReaderScreen.kt` (Block) | `QuranText.showsBismillahHeader` | `QuranDataTests` | Done |
| Surah and Juz index, search, continue reading | `QuranListScreen.kt`, `QuranViewModels.kt` | `QuranListView.swift` | `QuranUITests` | Done |
| Reader: right-to-left pages, bars on tap, font size 18–48, single bookmark, dark page, share text, index | `ReaderScreen.kt` | `ReaderView.swift`, `MushafPageView.swift` | `MushafTextTests`, `ReadingStoreTests`, `QuranUITests` | Done |
| Last read saved when the reader opens and per settled page | `ReaderViewModel.onPage` | `ReadingStore.setLastRead` | `ReadingStoreTests`, `QuranUITests` | Done |
| Decorative opening pages, page-curl animation, page-turn sound | `OpeningPage.kt`, `PageCurl.kt`, `PageTurnSound.kt` | – | – | Pending (visual only) |
| "Waan xifdiyay" memorised verses (Journey) | `ReaderScreen.kt` (`MemorizeDialog`), `SettingsStore.toggleMemorized` | `MemorizeSheet` in `ReaderView.swift`, `JourneyStore.toggleMemorized` | `JourneyStoreTests`, `QuranUITests` | Done. Lists the verses of the open page; ticking does not mark the page |
| Somali Quran translation | Not present on Android | Not added | – | Not planned without an authorised translation |

## Prayer, location and Qibla

| Area | Android evidence | iOS implementation | Tests | Status / blockers |
|---|---|---|---|---|
| Offline prayer time calculation, five methods, Africa/Mogadishu default | `PrayerTimesCalc.kt`, `CalcMethodTest.kt` | `Features/Prayer/Data/PrayerTimes.swift` | `PrayerTimesTests`, `PrayerSettingsTests` | Done. Values match the Android algorithm; they are not official mosque times |
| Next prayer and countdown | `PrayerScreen.kt`, `PrayerCountdown.kt` | `Features/Prayer/UI/PrayerView.swift` | `PrayerTimesTests`, `PrayerUITests` | Done |
| Manual prayer times (Auto switch off) | `core/data/SettingsStore.kt` (`setPrayerAuto`, `prayer_time_*`), `PrayerScreen.kt` (`TimeDialog`) | `PrayerSettings.setAuto` / `setTime`, time picker in `PrayerView.swift` | `PrayerSettingsTests`, `PrayerUITests` | Done. As on Android, turning Auto off copies today's times, they repeat daily, and the city and method pickers are hidden |
| Reminders at the time or 5/10/15 minutes before, per-prayer switches | `feature/prayer/reminder/`, `Prayer.kt` (`ReminderOffsets`) | `Features/Prayer/Reminders/` | `ReminderPlanTests`, `PrayerRemindersTests`, `PrayerUITests` | Done in CI. As on Android, sunrise has no switch and is always reminded, and the early alert applies to sunrise too. Permission is asked only when the switch is turned on. iOS allows 64 pending notifications, so at most 60 are planned and the list is refilled when the app opens. Delivery needs a physical-device check |
| Reminder modes Sound, Adhan, Vibration, Silent and "Tijaabi hadda" | `NotificationSection.kt`, `Prayer.kt` (`NotifyMode`), `NotificationHelper.kt` | `NotifyMode.swift`, `PrayerReminders.setMode` / `sendTest`, `ChoiceChips.swift` | `PrayerRemindersTests`, `PrayerUITests` | Done in CI. Same `notif_mode` key. Android starts with the adhan, iOS with the sound. iOS has no vibrate-only alert, so that mode plays a silent file made for this app; vibration needs a physical-device check. The test reminder comes after five seconds. The Android battery settings link has no iOS counterpart |
| Adhan sound choice | `AdhanScreen.kt`, `feature/prayer/reminder/` | System notification sound, with a note in the app | – | Waiting for the owner. The Android Madina recording is CC BY 3.0 but is an Ogg file longer than the 30 seconds iOS allows, so it needs an approved short version. The Makkah licence is unverified |
| City picker (15 cities) | `feature/location/` | `Cities` in `PrayerTimes.swift`, pickers in `PrayerView.swift` | `PrayerSettingsTests` | Done |
| Optional coarse location ("Isticmaal goobtayda") | `feature/location/LocationProvider.kt`, `LocationViewModel.kt`, `SettingsStore.effectiveCity` | `Features/Location/DeviceLocator.swift`, `PrayerSettings.setDeviceLocation` | `DeviceLocationTests`, `PrayerUITests` | Done. Permission is asked only when the button is tapped; denial falls back to the city list. Same keys and GPS default as Android; device location follows the device time zone. The place name comes from Apple reverse geocoding (Android uses Google). Needs a physical-device check |
| Place search and recent places | `feature/location/LocationPickerScreen.kt`, `PlaceGeocoder.kt`, `Place.kt` | – | – | Pending |
| Qibla bearing and compass | `QiblaMath.kt`, `QiblaScreen.kt` | `Features/Qibla/` | `QiblaMathTests` | Done in CI; sensor behaviour needs a physical device |
| Hijri date | `core/date/HijriDate.kt` | `Core/Date/HijriDate.swift` | `PrayerTimesTests` | Done |

## Remembrance

| Area | Android evidence | iOS implementation | Tests | Status / blockers |
|---|---|---|---|---|
| Tasbeeh 33×3 with haptics, skip and reset | `feature/tasbeeh/` | `Features/Tasbeeh/` | `TasbeehTests`, `TasbeehUITests` | Done. Tap sounds not copied: their licence is unknown |
| Morning, evening, after-prayer, sleep and daily adhkar | `feature/adhkar/` (Seen-Arabic, MIT) | `Features/Adhkar/` | `AdhkarTests`, `AdhkarUITests` | Done. Android notes the texts still need scholarly review |
| Duas (Quranic and Hisn al-Muslim), favourites, recent, counter | `assets/dua.json` (Apache 2.0), `feature/dua/` | `Features/Dua/` | `DuaTests`, `DuaUITests` | Done. Meanings marked unverified on Android |
| 99 Names with learning progress | `assets/names.json`, `feature/names/` | `Features/Names/` | `NamesTests`, `NamesUITests` | Done. Names marked unverified on Android. The `.ogg` recordings are not used (iOS cannot play them); Arabic text-to-speech is used instead |
| Tasbeeh history: today, week, streak, challenges, last 7 days, per dhikr | `feature/history/HistoryScreen.kt`, `StatsRepository.kt` | `Features/History/`, Taariikh tile on Home | `HistoryStatsTests`, `HomeUITests` | Done. Reads the same `day_<date>_<id>` counters as Android |
| Activity ("Hawshaada"): time in the app today and this week, time per area | `feature/history/ActivityScreen.kt`, `SettingsStore.dailyUsage` | `Features/Activity/`, activity box on Home | `UsageCalcTests`, `UsageTrackerTests`, `HomeUITests` | Done. Same `time_<date>_<area>` keys as Android. Time counts only while the app is active and is saved every 15 seconds |
| Daily Journey ("Safarka Maalinlaha ah"): check-in, streak, nine daily tasks, rewards at 1/3/7/14/30/100 days | `feature/journey/` (`JourneyLogic.kt`, `JourneyStore.kt`, `JourneyScreen.kt`) | `Features/Journey/`, streak box and Journey button on Home | `JourneyCalcTests`, `JourneyStoreTests`, `HomeUITests`, `QuranUITests` | Done. Same keys and Africa/Mogadishu day as Android. Bookmark, page theme, verse share, dua reading and favourites record their tasks. The theme task counts the app-wide dark mode and the reader page theme, and opens the menu as on Android |

## Protected audio and links

| Area | Android evidence | iOS implementation | Status / blockers |
|---|---|---|---|
| `/api/challenge`, `/api/session`, `/api/reciters`, `/api/audio` | `site/api/`, `docs/AUDIO_SECURITY.md` | – | **Blocked.** `/api/session` accepts only a Google Play Integrity token for `com.jidkajannada`. iOS needs a server change that verifies Apple App Attest; the backend is not changed from this repository. The Android app on `main` has no INTERNET permission and no audio client |
| Encrypted offline downloads | `docs/AUDIO_SECURITY.md` | – | Blocked by the above |
| `https://jidkajannada.macneyste.com/listen/...` links | `docs/APP_LINKS.md`, `site/listen.js` | – | Pending. Needs Associated Domains and a server `apple-app-site-association` file |

## Not taken from Android
- Android release tooling, Play Store listing, signing and `assetlinks.json`.
- The Makkah adhan recording (licence unverified).
- Tasbeeh tap sounds (licence unknown).
- `sura_names.ttf` (licence not documented).
