import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    var landed: Bool { arrived || !opensWithZoom || builtBeforeOpen }

    private var opensWithLightRows: Bool {
        opensWithZoom && !builtBeforeOpen && (isPlaylist || (popularSongs?.isEmpty ?? true))
    }

    var showsList: Bool { landed || !opensWithLightRows }

    var showsLightPage: Bool { opensWithLightRows && !listReady }

    func showListReady() {
        guard opensWithLightRows, !listReady else { return }
        #if DEBUG
        AlbumDrawClock.listReady(generation: drawGeneration)
        #endif
        listReady = true
    }

    private struct LightItem: Identifiable {
        let id: String
        let sectionTitle: String?
        let song: Song?
        let dividerStyle: SongRow.DividerStyle
    }

    private func lightItems(budget: Int) -> [LightItem] {
        let sections = AlbumSection.groups(of: songs)
        var items: [LightItem] = []
        for section in sections {
            if items.count >= budget { break }
            if let title = section.header {
                items.append(LightItem(id: "header-\(section.id)", sectionTitle: title, song: nil, dividerStyle: .indented))
            }
            for (index, song) in section.songs.enumerated() {
                if items.count >= budget { break }
                let last = section.id == sections.last?.id && index == section.songs.count - 1
                items.append(LightItem(id: "song-\(song.id)", sectionTitle: nil, song: song,
                                       dividerStyle: last ? .full : .indented))
            }
        }
        return items
    }

    var lightPage: some View {
        GeometryReader { proxy in
            let items = lightItems(budget: AlbumLightLayout.rowBudget(height: proxy.size.height + proxy.safeAreaInsets.bottom))
            let rowCount = items.filter { $0.song != nil }.count
            let firstSongID = items.first { $0.song != nil }?.id
            let shown = shownByID(items.compactMap(\.song))
            VStack(spacing: 0) {
                header(light: true)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(AlbumLightLayout.space)) } action: {
                        lightMatch.recordLight(header: $0)
                    }
                VStack(spacing: 0) {
                    ForEach(items) { item in
                        if let title = item.sectionTitle {
                            sectionHeader(title)
                        } else if let song = item.song {
                            lightRow(for: song, shown: song.sourceID.flatMap { shown[$0] },
                                     dividerStyle: item.dividerStyle, first: item.id == firstSongID)
                        }
                    }
                }
                .padding(.top, AlbumLightLayout.gap)
                .albumDrawMark("light rows \(rowCount)", generation: drawGeneration)
            }
            .padding(.top, AlbumLightLayout.top)
            .frame(width: proxy.size.width, alignment: .top)
        }
    }

    private func lightRow(for song: Song, shown: SongShown?, dividerStyle: SongRow.DividerStyle, first: Bool) -> some View {
        ZStack(alignment: Alignment(horizontal: .trailing, vertical: .center)) {
            SongRow(song: song, shown: shown, dividerStyle: dividerStyle,
                    isActive: song.sourceID != nil && song.sourceID == activeSourceID,
                    isPlaying: activeIsPlaying,
                    trailingReserve: trailingReserve(for: song, shown: shown),
                    light: true)
            HStack(spacing: 0) {
                SongVideoSwitchButton(song: song)
                    .allowsHitTesting(false)
                RowDownloadAccessory(song: song, shown: shown, tracked: tracksDownload(song), marksFavorite: marksFavorites)
                duplicateBadge(for: song, live: false)
                dotsMenu(for: song, live: false)
            }
        }
        .overlay(alignment: .bottom) {
            AlbumRowRule()
                .frame(height: Design.Line.hairline)
                .padding(.leading, dividerStyle == .full ? Design.Page.side : AlbumLightLayout.ruleLeading)
                .padding(.trailing, dividerStyle == .full ? Design.Page.side : AlbumLightLayout.ruleTrailing)
        }
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named(AlbumLightLayout.space)).minY } action: {
            if first { lightMatch.recordLight(firstRow: $0) }
        }
    }
}
