import SwiftUI

extension OnlineArtistView {
    /// Footer per the trace: About title + 3-line bio + MORE expander, then
    /// From / Born / Genre fact rows, then Similar Artists below. Born/From
    /// come from the ⓘ panel's own amp-api facts (`bornOrFormed`/`origin`),
    /// bio-opener parse behind that; the rows render whenever any of them
    /// has real data, bio or not.
    var aboutFooter: some View {
        ZStack {
            if hasFooterContent {
                VStack(alignment: .leading, spacing: Design.Space.m) {
                    if shownBio != nil {
                        HStack {
                            Text("About \(artist.name)")
                                .font(.system(size: Design.TextSize.title3, weight: .bold))
                                .foregroundStyle(.white)
                            Spacer()
                            Text(showFullBio ? "LESS" : "MORE")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(ModSettings.themePink)
                        }
                        .padding(.horizontal, Design.Page.side)
                        .padding(.top, Design.Page.sectionTop)
                        Text(shownBioText)
                            .font(.system(size: Design.TextSize.footnote))
                            .foregroundStyle(.secondary)
                            .tint(ModSettings.accent)
                            .lineLimit(showFullBio ? nil : 3)
                            .padding(.horizontal, Design.Page.side)
                    } else {
                        // No bio: the fact rows open the footer, so they carry
                        // the top padding the About title normally provides.
                        Spacer().frame(height: Design.Page.sectionTop)
                    }
                    if let from = page?.bornFacts.from {
                        factRow(label: "From", value: from)
                    }
                    if let born = page?.bornFacts.born {
                        factRow(label: "Born", value: born)
                    }
                    if let genre = topGenre {
                        factRow(label: "Genre", value: genre)
                    }
                    if let photoCredit {
                        factRow(label: "Photo", value: photoCredit)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture { withAnimation(.snappy) { showFullBio.toggle() } }
            }
        }
        .task(id: artist.name) {
            _ = await ArtistPhotos.photo(artist.name)
            photoCredit = ArtistPhotos.credit(artist.name)
        }
        .task(id: artist.name) {
            wikiBio = await DescriptionLookup.artist(artist.name)
        }
    }

    /// Footer renders when the page has a bio or any fact row to show.
    private var hasFooterContent: Bool {
        if shownBio != nil { return true }
        if page?.bornFacts.born != nil || page?.bornFacts.from != nil { return true }
        return topGenre != nil || photoCredit != nil
    }

    /// Page `"genre"` first (the ⓘ facts' own value), lookup tags behind.
    private var topGenre: String? {
        if let g = page?.genres.first { return g }
        let genres = songs.compactMap { $0.genre }
        guard !genres.isEmpty else { return nil }
        var counts: [String: Int] = [:]
        for g in genres { counts[g, default: 0] += 1 }
        return counts.max { $0.value < $1.value }?.key
    }

    private func factRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.xxs) {
            Text(label)
                .font(.system(size: Design.TextSize.caption))
                .foregroundStyle(.tertiary)
            Text(value)
                .font(.system(size: Design.TextSize.callout))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, Design.Page.side)
        .padding(.top, Design.Space.l)
    }
}
