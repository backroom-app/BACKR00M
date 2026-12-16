import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

extension NowPlayingView {
    /// The reference app's artist-line menu: each row names where it goes underneath.
    func artistMenuRows() -> [UIMenuElement] { artistMenuRows(albumSymbol: "square.stack") }

    /// The 3-dot menu draws Go to Album with a note-in-square; the artist menu uses square.stack.
    func artistMenuRows(albumSymbol: String) -> [UIMenuElement] {
        var rows = TrackNavMenuRows.rows(for: currentTrack, albumSymbol: albumSymbol)
        #if DEBUG
        if let track = currentTrack, currentShown?.rating != .plain {
            let clean = CleanLibrary.shared.record(for: track.id)
            let title = clean == nil ? "Make Clean" : clean?.playClean == true ? "Play Explicit" : "Play Clean"
            rows.append(UIAction(title: title, image: UIImage.icon(systemName: "checkmark.shield")) { _ in
                cleanTrack = track
            })
        }
        #endif
        return rows
    }

    /// Now Playing art slot (video / cover / neutral placeholder), split
    /// out of `body` — the whole-screen expression timed out the solver.
    /// Star/3-dot trailing actions, split out of `titleRow` (solver timeout).
    var titleActions: some View {
                HStack(spacing: Design.Space.xl) {
                    if SongComments.enabled {
                        SongCommentCountButton(isOn: commentsOpen) { showPane(.comments) }
                            .disabled(currentTrack == nil)
                    }
                    // Favorite star for the CURRENT song (per-track, persisted).
                    Button {
                        if let currentTrack { LibraryState.shared.apply(.favoriteToggled(currentTrack)) }
                    } label: {
                        // Semibold: the reference app's stroke measured 1.29x ours at regular (IMG_0404).
                        // FIX(star-center): the SF star glyph carries extra
                        // whitespace below its optical center (offsetY).
                        IconBox(systemName: FavoriteSymbol.state(songFavorited),
                                size: 32,
                                font: .system(size: Design.NowPlaying.favoriteIconFont, weight: .semibold),
                                offsetY: -0.75)
                            .playerGlyph(in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(songID == nil)
                    // 3-dot circle: TAP opens a context-menu-style list with
                // Favorite/Unfavorite and Add to Playlist for the current song.
                // 3-dot menu as a real UIButton: the ONLY way to host the
                // draggable speed/sleep sliders inside the menu
                // (UICustomViewMenuElement). Tap = menu; rows mirror the old
                // SwiftUI menu. See DotMenuButton.
                DotMenuButton(
                        favorited: songFavorited,
                        enabled: songID != nil && currentTrack != nil,
                        onToggleFavorite: {
                            if let currentTrack { LibraryState.shared.apply(.favoriteToggled(currentTrack)) }
                        },
                        onAddToPlaylist: {
                            if let track = currentTrack { AddToPlaylist.present([track]) }
                        },
                        onTrackInfo: {
                            if let track = currentTrack { infoTrackItem = track }
                        },
                        plain: true,
                        track: currentTrack,
                        navRows: { artistMenuRows(albumSymbol: "music.note.square") }
                    )
                .frame(width: Design.Control.small, height: Design.Control.small)
                .playerGlyph(in: Circle())
                // Original D5 presentation: a genuine SwiftUI popover with
                // the view's own ideal size — single glass by nature.
                // Item-based so it can never open empty.
                .popover(item: $infoTrackItem) { track in
                    TrackInfoPopoverView(track: track, in: LibraryState.shared.queueSongs)
                        .presentationCompactAdaptation(.popover)
                        .coversBars()
                }
                }
    }
}
