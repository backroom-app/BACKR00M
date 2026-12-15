import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    func resultsList(height: Double, scrolls: Bool) -> some View {
                    List {
                Group {
                if isLanding { recentSection }
                if isLanding { genreSection }
                if !isLanding, scope == .library { librarySections }
                if !isLanding, scope == .lyrics { lyricSection }
                if !isLanding, scope == .appleMusic {
                    // Suggestions, above the results, the way the trace has
                    // them: a 49 px magnifier at x=66 (16.3 pt at 22 pt), text
                    // starting at x=137 (45.7 pt), one row per 156 px (52 pt)
                    // with a divider on the row boundary.
                    if !catalog.suggestions.isEmpty { suggestionSection }
                    // One list, every kind, in the store's own order — songs,
                    // albums, singles, playlists, artists and music videos
                    // interleaved, the way the Music app draws a search. This
                    // was two blocks (an "Albums" section above a separate
                    // results section) until the ranked page showed that the store
                    // orders all of those kinds in one list, and that order is
                    // the screen.
                    resultsSection
                    // One section per online source that actually returned hits.
                    // Failing sources are silently omitted (no error banner —
                    // most community sources are flaky without keys).
                    moduleResultSections
                }
                if nothingFound {
                    Section {
                        Text("No results")
                            .font(.body)
                            .foregroundStyle(Palette.secondaryText)
                            .frame(maxWidth: .infinity, minHeight: noResultsHeight)
                    }
                }
                if scope == .appleMusic, catalog.isShowingCached, !catalog.sections.isEmpty {
                    Section {
                        Text("Showing saved results — some sources are unavailable right now.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(Self.rowInsets)
                }
                // A plain list: no grouped grey container behind the rows. The
                // rows themselves already draw no background, so this is what
                // makes the results read like a library list on black rather
                // than like a settings screen.
                .listStyle(.plain)
                .pageSwipe(pageCount: SearchScope.allCases.count, onChanged: swipeScope, onEnded: endScopeSwipe)
                .scrollContentBackground(.hidden)
                // A drag moves the keyboard with the list instead of
                // dismissing it outright (the reference app's behaviour), so the
                // field cannot silently lose focus on a small scroll.
                .scrollDismissesKeyboard(.immediately)
                .ignoresSafeArea(.keyboard)
                // The scope switcher floats over the results in Liquid Glass:
                // a safe-area inset keeps it pinned while rows scroll
                // underneath it, blurring behind the glass like the reference app.
                // The 10 pt bottom padding preserves the measured gap between
                // the switcher and the first row below it.
                .contentMargins(.top, 0, for: .scrollContent)
                .scrollDisabled(!scrolls)
                .contentMargins(.bottom, keyboardOverlap, for: .scrollContent)
                .onScrollGeometryChange(for: [Bool].self) { geo in
                    [geo.contentOffset.y + geo.contentInsets.top <= 1,
                     geo.contentOffset.y + geo.containerSize.height >= geo.contentSize.height + geo.contentInsets.bottom - 1]
                } action: { _, edges in
                    resultsAtTop = edges[0]
                    resultsAtBottom = edges[1]
                }
                .mask(ListFadeMask(atTop: resultsAtTop, atBottom: resultsAtBottom || !scrolls))
                .frame(height: height)
    }

    var nothingFound: Bool {
        !isLanding && typingPaused && resultRowCount == 0 && !(scope == .lyrics && lyricIndex == nil) && !catalog.isSearching && !moduleSearching
    }

    var isLanding: Bool {
        query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.secondaryText)
            .padding(.top, Design.Space.m)
    }

    var resultRowCount: Int {
        switch scope {
        case .library:
            return libraryHits.count
        case .appleMusic:
            return catalog.suggestions.count + catalog.rows.count
                + moduleSections.reduce(0) { $0 + $1.hits.count }
        case .lyrics:
            return lyricHits.count
        }
    }

    /// The catalog half of the list, in pieces. These were inline in
    /// `SearchView.body` until that body outgrew what the type checker will
    /// build in reasonable time — it failed outright once the suggestion rows
    /// and the explicit badge were added, with no line to point at beyond
    /// `var body`.
    @ViewBuilder
    private var suggestionSection: some View {
        Section {
            ForEach(catalog.suggestions, id: \.self) { term in
                suggestionRow(term)
            }
        }
    }

    @ViewBuilder
    private var resultsSection: some View {
        let shown = Self.shownByID(catalog.rows.compactMap { row -> MediaItem? in
            if case .song(let song) = row { return song }
            return nil
        })
        Section {
            ForEach(catalog.rows) { row in
                rowView(row, shown: shown)
                    // The trace has rows starting at 20 pt (artwork at x=60 px);
                    // a plain list insets to 16.
                }
        }
    }

    @ViewBuilder
    private var moduleResultSections: some View {
        ForEach(moduleSections) { section in
            let shown = Self.shownByID(section.hits)
            Section {
                sectionTitle(section.name)
                ForEach(section.hits) { song in
                    Button { press { playModule(song, in: section) } } label: {
                        featureRow(artworkURL: song.artworkURL,
                                   title: song.title,
                                   subtitle: kindSubtitle("Song", artist: song.artistName),
                                   songID: song.id, shown: shown[song.id] ?? LibraryState.shared.shown(song)) {}
                    }
                    .buttonStyle(.plain)
                    .contentShape(Rectangle())
                    .songMenu(song)
                }
            }
        }
    }
}
