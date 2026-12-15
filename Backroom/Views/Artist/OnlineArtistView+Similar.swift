import SwiftUI

extension OnlineArtistView {
    // MARK: Similar Artists + About footer

    private var similarCards: [ApplePageCard] { pageCards("Similar Artists") }

    var similarSection: some View {
        Group {
            if !similarCards.isEmpty {
                sectionHeaderButton("Similar Artists", turned: similarExpanded) {
                    withAnimation(.snappy) { similarExpanded.toggle() }
                }
                if similarExpanded {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Design.Space.l, alignment: .top),
                                             count: 3),
                              alignment: .leading, spacing: Design.Space.xxl) {
                        ForEach(similarCards, id: \.self) { card in
                            similarCell(card)
                        }
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.vertical, Design.Space.l)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(alignment: .top, spacing: Design.Space.l) {
                            ForEach(similarCards, id: \.self) { card in
                                similarCell(card)
                            }
                        }
                        .padding(.horizontal, Design.Page.side)
                        .padding(.vertical, Design.Space.xs)
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.viewAligned)
                }
            }
        }
    }

    private func similarCell(_ card: ApplePageCard) -> some View {
        NavigationLink {
            if let id = card.storeID {
                OnlineArtistView(artist: OnlineArtist(
                    provider: .itunes,
                    artistID: id,
                    name: card.title,
                    artworkURL: card.artworkURL,
                    subtitle: "Artist"))
            }
        } label: {
            VStack(alignment: .center, spacing: Design.Space.m) {
                ArtistPhotoView(name: card.title, size: Design.Artist.circleCardWidth, known: card.artworkURL)
                Text(card.title)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .frame(width: Design.Artist.circleCardWidth)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(card.storeID == nil)
    }
}
