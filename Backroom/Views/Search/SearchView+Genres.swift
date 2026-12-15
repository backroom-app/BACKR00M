import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    @ViewBuilder
    var genreSection: some View {
        if !genreCards.isEmpty {
            Section {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Design.Search.genreGridGap), count: 3), spacing: Design.Search.genreGridGap) {
                    ForEach(Array(genreCards.enumerated()), id: \.element.name) { index, card in
                        let colors = Palette.genreCards[index % Palette.genreCards.count]
                        Button {
                            press {
                                query = card.name
                                catalog.search(card.name)
                                rememberSearch(card.name)
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                                Text(card.name)
                                    .font(.system(size: Design.TextSize.footnote, weight: .bold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                Text(card.count == 1 ? "1 song" : "\(card.count) songs")
                                    .font(.system(size: Design.Search.genreCountSize, weight: .semibold))
                                    .opacity(0.75)
                            }
                            .foregroundStyle(.white)
                            .padding(Design.Space.m)
                            .frame(maxWidth: .infinity, minHeight: Design.Search.genreCardHeight, alignment: .topLeading)
                            .modifier(GenreCardGlass(colors: colors))
                            .contentShape(RoundedRectangle(cornerRadius: Design.Corner.card, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listRowInsets(Self.rowInsets)
            } header: {
                Text("Your Genres")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                    .listRowInsets(Self.rowInsets)
            }
        }
    }
}

private struct GenreCardGlass: ViewModifier {
    let colors: [Color]

    func body(content: Content) -> some View {
        content
            .background(colors.last ?? .clear, in: RoundedRectangle(cornerRadius: Design.Corner.card, style: .continuous))
            .overlay { GlassRim(corner: Design.Corner.card) }
    }
}
