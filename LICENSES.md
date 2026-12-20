# Third-party content and licences

## Quran text (`JidkaJannada/Resources/Quran/quran.json`)
- Source: npm package `quran-json` 3.1.2 (https://github.com/risan/quran-json), package licence **CC BY 4.0**.
- The Arabic Uthmani text originates from the **Tanzil Project** (https://tanzil.net) and is distributed under the Tanzil terms (CC BY 3.0): the text must not be changed and the source must be credited. Terms: https://tanzil.net/docs/text_license
- The text was not typed or generated; it is the unchanged dataset. The Somali surah names (`so`) belong to the Jidka Jannada app.
- The file is the same as the one used by the Jidka Jannada Android app.

## Fonts: Amiri and Amiri Quran (`JidkaJannada/Resources/Fonts/`)
- Amiri 1.000, https://github.com/aliftype/amiri, Copyright 2010-2022 The Amiri Project Authors.
- **SIL Open Font License 1.1**, full text: [docs/licenses/OFL-Amiri.txt](docs/licenses/OFL-Amiri.txt). The font files are unmodified; only the file names differ.

## Duas (`JidkaJannada/Resources/Dua/dua.json`)
- Quranic duas store only surah and verse numbers; their Arabic text is read from the Tanzil dataset above, unchanged.
- The Arabic text of the hadith duas (Hisn al-Muslim, field `text`) comes from my-prayers/muslim-data-flutter v2.7.0, https://github.com/my-prayers/muslim-data-flutter, **Apache License 2.0** (full text: [docs/licenses/Apache-2.0.txt](docs/licenses/Apache-2.0.txt)). Changes made by the Jidka Jannada app: accompanying instructions were removed from some entries and references were shortened. Only duas whose source starts with Al-Bukhari or Muslim were kept.
- Categories and Somali meanings belong to the Jidka Jannada app and are marked as not yet checked by scholars.

## Names of Allah (`JidkaJannada/Resources/Names/names.json`)
- The list, readings and Somali meanings belong to the Jidka Jannada app (same file as Android, `needsReview: true`).
- The meanings have not yet been checked by scholars; the app says so on the Names screen.

## Mushaf pages (`JidkaJannada/Resources/Quran/quran_pages.txt`)
- Start verse of each of the 604 Madinah Mushaf pages, from Tanzil `quran-data.xml` (metadata, CC BY 3.0, https://tanzil.net).
