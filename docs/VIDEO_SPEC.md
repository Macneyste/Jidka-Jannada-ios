# Android look and behaviour (video of 2026-12-21)

Written from the owner's 42-second screen recording of the Android app in English, checked against the
Android source. The recorded design is on the Android branch `feat/audio-player`, not on `main`; that branch is
the reference for the bottom bar and the Quran tab. Times are positions in the recording.

## Shell
- **Bottom bar** (all tabs): dark green gradient `#00281C` to `#001B14` with a thin gold line on top. Tabs: Home, Prayer, Quran, Dua, Names of Allah. Idle icons and labels are muted gold `#CDB57A`. The active icon is white on a green gradient pill (`#00A06C` to `#006846`) with a gold border, and its label is `#3DDB9A`.
- **Menu button** (0:02): three lines at the top left of every tab. Pages opened from a tab show a back arrow instead.

## Drawer (0:05 to 0:08)
- About 78% of the width over a dimmed page. Green header with the logo and "Jidka Jannada"; cream list with rounded top corners; a faint green mosque drawing behind the end of the list.
- Location row (highlighted, shows the city), Language, Volume, Settings, Mosque near me, Dark mode switch.
- Share, Add to Google Calendar.
- CONTACT US: Send us an email, Report an issue, Suggest a feature.
- JIDKA JANNADA: About, Rate the app, Invite friends, Privacy policy, current version.
- SOMAST: Our website, Our apps on Android.

## Home (0:02 to 0:04)
- Prayer card: date, Hijri date, NEXT, prayer name, large time, "NOW: Asr · 15:21" in gold, "Ends in 2:31:07" counting every second. A glowing sun behind a mosque skyline on the right. Five prayer times in a darker strip, the next one in gold.
- One row of five tiles: Adhkar, Qibla, Tasbeeh, Dua, History.
- "My engagement": This week (minutes), Streak (days), green "Daily Journey, Continue ›" button.
- Dark green "Continue reading" card with the surah and verse.

## Prayer (0:10 to 0:12)
- Date with previous and next day, six rows (sunrise muted), countdown on the next prayer, a speaker icon per prayer.
- "Prayer notifications" switch; chips Sound, Adhan, Vibration, Silent; "Choose adhan" while Adhan is chosen; "Remind me before" chips None, 5, 10, 15 min; "Try it now" button; battery settings link (Android only).
- "Location and times" card with "Open".

## Quran (0:12 to 0:18, 0:31)
- Always dark green. Header with a gold arch, a mosque with a crescent, a hanging lantern, the title and a gold "Listen" pill.
- Surah and Juz segmented control, search field, "Continue reading" card with a Quran on a stand.
- Surah cards: number in a gold eight-pointed star, name, "7 verses · Makki", green Arabic name, chevron.
- Reader page: ornate green and gold frame, juz and surah name on top, page number at the bottom.

## Dua (0:20 to 0:23)
- Title beside a sand-coloured mosque, search field, tabs Categories, Favorites, Recent ("Nothing here yet." when empty).
- Three-column grid: Morning Adhkar, Evening Adhkar, All Quranic duas, then the dua categories, each with its own icon.

## Names (0:25 to 0:30)
- Title, subtitle, "You learned 0 / 99", progress line, "Start learning" and "Listen to all" (changes to "Stop" while playing), search.
- Rows: number, reading, meaning, Arabic name, speaker button. While playing, the list follows the current name.

## Other pages
- **Adhkar** (0:33): chips Morning, Evening, After the prayer, Sleep; progress; large round counter with Previous and Next.
- **Qibla** (0:35): green header, card with the city, compass with degree marks and the Kaaba on the needle.
- **Tasbeeh** (0:37): green page, gold "DHIKR 1 / 3 · 0/33" badge, dhikr text, string of beads, three jars (green, red, gold), "Tap to count", "Start over" and "Next ›".
- **History** (0:40): Today, This week, Streak, challenge chips 3, 7, 14, 30, 100, next challenge with progress, last 7 days chart.
