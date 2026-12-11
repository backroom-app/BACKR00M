import SwiftUI

struct SettingRow<Content: View>: View {
    @ObservedObject private var mod = ModSettings.shared
    var title: String?
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.m) {
            if let title {
                Text(title)
            }
            content
        }
        .padding(.vertical, Design.Space.xs)
        .tint(mod.accentColor)
    }
}

struct SettingsSongRow<Trailing: View>: View {
    let artwork: URL?
    let title: String
    let subtitle: String
    let place: BoxRowPlace?
    let trailing: Trailing

    init(artwork: URL?, title: String, subtitle: String, place: BoxRowPlace? = .middle, @ViewBuilder trailing: () -> Trailing) {
        self.artwork = artwork
        self.title = title
        self.subtitle = subtitle
        self.place = place
        self.trailing = trailing()
    }

    var body: some View {
        SettingsArtRow(title: title, subtitle: subtitle, place: place) {
            if let artwork {
                ArtworkView(url: artwork, size: SettingsArtRow<EmptyView, EmptyView>.artSide, fit: SettingsArtRow<EmptyView, EmptyView>.artFit)
            } else {
                Rectangle()
                    .fill(.quaternary)
                    .overlay(Image(icon: "music.note").foregroundStyle(.secondary))
                    .picture(SettingsArtRow<EmptyView, EmptyView>.artSide, SettingsArtRow<EmptyView, EmptyView>.artFit)
            }
        } trailing: {
            trailing
        }
    }
}

struct SettingsArtRow<Art: View, Trailing: View>: View {
    static var artSide: CGFloat { 44 }
    let title: String
    let subtitle: String
    var place: BoxRowPlace? = .middle
    @ViewBuilder let art: () -> Art
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        if let place {
            row.pictureBoxRow(Self.artSide, place, trailing: Design.Space.xl)
        } else {
            row
        }
    }

    private var row: some View {
        HStack(spacing: Design.Space.l) {
            art()
                .frame(width: Self.artSide, height: Self.artSide)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(title)
                    .font(.body)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(Palette.secondaryText)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            trailing()
        }
        .frame(minHeight: Self.artSide)
    }

    static var artFit: PictureFit { .person }
}

extension SettingsArtRow where Trailing == EmptyView {
    init(title: String, subtitle: String, place: BoxRowPlace? = .middle, @ViewBuilder art: @escaping () -> Art) {
        self.init(title: title, subtitle: subtitle, place: place, art: art) { EmptyView() }
    }
}

extension SettingsSongRow where Trailing == EmptyView {
    init(artwork: URL?, title: String, subtitle: String, place: BoxRowPlace? = .middle) {
        self.init(artwork: artwork, title: title, subtitle: subtitle, place: place) { EmptyView() }
    }
}

struct RowChevron: View {
    var body: some View {
        Image(icon: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
    }
}
