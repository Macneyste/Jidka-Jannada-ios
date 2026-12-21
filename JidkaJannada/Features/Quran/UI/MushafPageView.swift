import SwiftUI

/// One Mushaf page: surah banner and Bismillah where a surah starts, then the flowing verses.
struct MushafPageView: View {
    let pageNumber: Int
    let segments: [QuranPages.Segment]
    let surahs: [SurahText]
    let fontSize: CGFloat
    let colors: PageColors
    let bookmark: VerseRef?

    var body: some View {
        ScrollView(.vertical) {
            VStack(spacing: fontSize * 0.5) {
                ForEach(segments, id: \.surah) { segment in
                    let surah = surahs[segment.surah - 1]
                    if segment.verses.lowerBound == 1 {
                        SurahBanner(nameArabic: surah.surah.nameArabic, colors: colors)
                        if QuranText.showsBismillahHeader(surah: segment.surah) {
                            Text(surahs[0].verses[0])
                                .font(.quran(size: fontSize))
                                .foregroundStyle(colors.ink)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    Text(MushafText.attributed(surah: surah, verses: segment.verses, bookmark: bookmark, colors: colors))
                        .font(.quran(size: fontSize))
                        .foregroundStyle(colors.ink)
                        .lineSpacing(fontSize * 0.45)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                Text(QuranText.arabicDigits(pageNumber))
                    .font(.arabic(size: 16))
                    .foregroundStyle(colors.frame)
                    .accessibilityLabel(tr("Bog \(pageNumber)"))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 28)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
    }
}

private struct SurahBanner: View {
    let nameArabic: String
    let colors: PageColors

    var body: some View {
        Text("سُورَةُ \(nameArabic)")
            .font(.arabic(size: 22))
            .foregroundStyle(colors.ink)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(colors.frame, lineWidth: 1.5)
                    .background(RoundedRectangle(cornerRadius: 10).fill(colors.frame.opacity(0.08)))
            )
            .accessibilityAddTraits(.isHeader)
    }
}
