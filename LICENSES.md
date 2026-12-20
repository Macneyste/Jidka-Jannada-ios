# Third-party content and licences

The full licence texts are bundled with the app in `JidkaJannada/Resources/Licenses/` and shown in the app under Hoyga → Ku saabsan.

## Quran text (`JidkaJannada/Resources/Quran/quran.json`)
- Source: npm package `quran-json` 3.1.2 (https://github.com/risan/quran-json), package licence **CC BY 4.0**.
- The Arabic Uthmani text originates from the **Tanzil Project** (https://tanzil.net) and is distributed under the Tanzil terms (CC BY 3.0): the text must not be changed and the source must be credited. Terms: https://tanzil.net/docs/text_license
- The text was not typed or generated; it is the unchanged dataset. The Somali surah names (`so`) belong to the Jidka Jannada app.
- The file is the same as the one used by the Jidka Jannada Android app.

## Fonts: Amiri and Amiri Quran (`JidkaJannada/Resources/Fonts/`)
- Amiri 1.000, https://github.com/aliftype/amiri, Copyright 2010-2022 The Amiri Project Authors.
- **SIL Open Font License 1.1**, full text: [JidkaJannada/Resources/Licenses/OFL-Amiri.txt](JidkaJannada/Resources/Licenses/OFL-Amiri.txt). The font files are unmodified; only the file names differ.

## Adhkar (`JidkaJannada/Features/Adhkar/AdhkarCatalog+Data.swift`)
- Generated from the Android catalog; Quranic items are read from the Tanzil dataset above.
- Morning and evening Arabic texts, counts and references: Seen-Arabic/Morning-And-Evening-Adhkar-DB, https://github.com/Seen-Arabic/Morning-And-Evening-Adhkar-DB, **MIT License** (also in [JidkaJannada/Resources/Licenses/MIT-SeenArabic.txt](JidkaJannada/Resources/Licenses/MIT-SeenArabic.txt)):

  > Copyright (c) 2024 Seen Arabic
  >
  > Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
  >
  > The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
  >
  > THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
- The evening "fath" text and the after-prayer and sleep hadith texts come from my-prayers/muslim-data-flutter (Apache License 2.0, see below).
- Short dhikr phrases, titles, descriptions and Somali meanings belong to the Jidka Jannada app. The Android app notes that the hand-written adhkar still need review by a religious scholar.

## Duas (`JidkaJannada/Resources/Dua/dua.json`)
- Quranic duas store only surah and verse numbers; their Arabic text is read from the Tanzil dataset above, unchanged.
- The Arabic text of the hadith duas (Hisn al-Muslim, field `text`) comes from my-prayers/muslim-data-flutter v2.7.0, https://github.com/my-prayers/muslim-data-flutter, **Apache License 2.0** (full text: [JidkaJannada/Resources/Licenses/Apache-2.0.txt](JidkaJannada/Resources/Licenses/Apache-2.0.txt)). Changes made by the Jidka Jannada app: accompanying instructions were removed from some entries and references were shortened. Only duas whose source starts with Al-Bukhari or Muslim were kept.
- Categories and Somali meanings belong to the Jidka Jannada app and are marked as not yet checked by scholars.

## Names of Allah (`JidkaJannada/Resources/Names/names.json`)
- The list, readings and Somali meanings belong to the Jidka Jannada app (same file as Android, `needsReview: true`).
- The meanings have not yet been checked by scholars; the app says so on the Names screen.

## Mushaf pages (`JidkaJannada/Resources/Quran/quran_pages.txt`)
- Start verse of each of the 604 Madinah Mushaf pages, from Tanzil `quran-data.xml` (metadata, CC BY 3.0, https://tanzil.net).
