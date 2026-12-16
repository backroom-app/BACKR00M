import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    // MARK: - header (identical in both traces)

    func loadTallCover() async {
        guard modSettings.animatedCovers, !isPlaylist else {
            if tallURL != nil { withAnimation(.smooth(duration: 0.45)) { tallURL = nil } }
            return
        }
        let found = await Covers.albumMotion(albumTitle: album.title, artist: album.artists, type: "tall")
        guard !Task.isCancelled, found != tallURL else { return }
        withAnimation(.smooth(duration: 0.45)) { tallURL = found }
    }

    private var headerLayout: AlbumHeaderLayout {
        .choose(hasTallCover: tallURL != nil, animatedCoversOn: modSettings.animatedCovers, isPlaylist: isPlaylist)
    }

    private func titleBlock(light: Bool) -> some View {
        Group {
            if let trailing = headerTrailing {
                HStack(spacing: 0) {
                    Color.clear.frame(width: Design.Control.tap)
                    VStack(spacing: 0) {
                        titleText
                        artistsText(light: light)
                        subtitleLine(light: light)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    trailing.frame(width: Design.Control.tap)
                }
            } else {
                VStack(spacing: 0) {
                    titleText
                    artistsText(light: light)
                    subtitleLine(light: light)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func tallHeader(url: URL) -> some View {
        let width = UIScreen.main.bounds.width
        let height = AlbumHeaderLayout.coverHeight(width: width, titleBlockHeight: Design.Album.tallTitleBlock)
        let total = height + topBarBottom
        let fade = AlbumHeaderLayout.fadeStart(coverHeight: total) / total
        return ZStack(alignment: .bottom) {
            FrameVideoView(url: url, paused: !shownInPager)
                .id(url)
                .frame(width: width, height: total)
                .clipped()
                .overlay {
                    LinearGradient(colors: [.clear, .black.opacity(Design.Album.tallScrimOpacity)],
                                   startPoint: .center, endPoint: .bottom)
                }
                .mask {
                    LinearGradient(stops: [.init(color: .black, location: fade), .init(color: .clear, location: 1)],
                                   startPoint: .top, endPoint: .bottom)
                }
                .allowsHitTesting(false)
            VStack(spacing: 0) {
                titleBlock(light: false)
                pillsRow
            }
            .padding(.bottom, Design.Album.tallTitleBottom)
        }
        .frame(width: width, height: total)
        .padding(.top, -(topBarBottom + Design.Album.albumScrollContentTop))
        .transition(.opacity)
    }

    func header(light: Bool) -> some View {
        VStack(spacing: 0) {
            if !light, headerLayout == .fullBleed, let tallURL {
                tallHeader(url: tallURL)
                    .albumDrawMark("artwork", generation: drawGeneration)
            } else {
                artwork(light: light)
                    .albumDrawMark("artwork", generation: drawGeneration)
                    .frame(maxWidth: .infinity)
                    .overlay { shelfArrows }
                titleBlock(light: light)
                pillsRow
            }
            descriptionBlock
            fullDivider
                // Reference divider 597.33; ours measured 598.67 with the
                // description block 1.49 taller after the body-size fix, so
                // 19.3 - (1.34 + 0.91).
                // 17.19: the block is 0.48 shorter at 15.1, so the divider
                // keeps its 597.33.
                .padding(.top, Design.Album.headerDividerTop)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.bottom, Design.Album.headerBottomPad)
    }

    private var shelfArrows: some View {
        HStack(spacing: 0) {
            if pagerArrows.back { PagerArrow(icon: "chevron.left") }
            Spacer(minLength: 0)
            if pagerArrows.forward { PagerArrow(icon: "chevron.right") }
        }
        .padding(.horizontal, Design.Page.side)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var titleText: some View {
        Text(album.title)
            .font(.system(size: Design.TextSize.title2, weight: .bold))
            .foregroundStyle(.white)
            // Ink-box frame (not the full line box): single-line titles
            // space exactly against the measured gaps, wrapped titles
            // still grow via minHeight.
            .fixedSize(horizontal: false, vertical: true)
            // Box = cap-height ink (15.3) for one line, growing a line pitch per
            // wrapped line. Done by cancelling the font's own extra line box
            // instead of a minHeight, which only sets a floor: the natural
            // 26pt box won whenever layout didn't happen to squeeze the Text,
            // and the title->artist gap doubled (measured on device).
            .padding(.bottom, -(UIFont.systemFont(ofSize: Design.TextSize.title2, weight: .bold).lineHeight - Design.Album.songDuplicateBottomPadding))
            // Reference title cap top 396.33 (cap ink 15.33 tall at 22pt
            // bold — identical to ours); measured on device at 402.67, so
            // the whole text stack sat 6.34 low and squeezed the gap to
            // the artist line. 21.6 - 6.34.
            // 27.59 = 21.93 + 5.66: the calibrated screen was laid out in a header row 11.33
            // taller than its content (centred, so 5.66 above and below). The title box is
            // exact now, so the same 5.66 is spelled out here and on the header's bottom.
            .padding(.top, Design.Album.headerTitleTop)   // 15.26 + the art's 6.67 + 5.66
    }

    private func artwork(light: Bool) -> some View {
        Group {
            if let coverItems, !coverItems.isEmpty {
                MosaicArtworkView(items: coverItems, size: ArtworkView.albumHeaderSide)
            } else if light {
                coverImage
            } else {
                coverImage
                    .animatedCover(album: isPlaylist ? nil : album.title, artist: album.artists,
                                   side: ArtworkView.albumHeaderSide, fetch: true,
                                   paused: !shownInPager)
            }
        }
        .overlay {
            if let editCart, editCart.editingCover {
                CoverEditButtons(onChoosePhoto: editCart.onChoosePhoto,
                                 onPaste: editCart.onPasteCover,
                                 onOtherCovers: editCart.onOtherCovers,
                                 onClose: editCart.onArtwork)
                    .transition(.opacity)
            }
        }
        .animation(.smooth(duration: 0.3), value: editCart?.editingCover == true)
        .shadow(color: .black.opacity(0.4), radius: 30, y: 10)
        .modifier(HeaderArtToy(enabled: !light && editCart?.editingCover != true))
        #if DEBUG
        .opacity(snapFlash ? 0.3 : 1)
        .onTapGesture(count: 3) { snapArtwork() }
        .onLongPressGesture(minimumDuration: 0.8) { snapArtwork() }
        #endif
    }

    private var coverImage: some View {
        ArtworkView(url: album.artworkURL, size: ArtworkView.albumHeaderSide)
    }

    #if DEBUG
    /// Fires a window snapshot and flashes the art as acknowledgement.
    private func snapArtwork() {
        DebugSnapshot.save()
        snapFlash = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { snapFlash = false }
    }
    #endif
}
