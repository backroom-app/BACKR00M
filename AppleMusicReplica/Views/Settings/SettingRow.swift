import SwiftUI

struct SettingRow<Content: View>: View {
    @ObservedObject private var mod = ModSettings.shared
    var title: String?
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title)
            }
            content
        }
        .padding(.vertical, 4)
        .tint(mod.accentColor)
    }
}

struct SettingsSongRow<Trailing: View>: View {
    let artwork: URL?
    let title: String
    let subtitle: String
    let trailing: Trailing

    init(artwork: URL?, title: String, subtitle: String, @ViewBuilder trailing: () -> Trailing) {
        self.artwork = artwork
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing()
    }

    var body: some View {
        SettingsArtRow(title: title, subtitle: subtitle) {
            if let artwork {
                ArtworkView(url: artwork, size: SettingsArtRow<EmptyView, EmptyView>.artSide, cornerRadius: 6)
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(.quaternary)
                    .overlay(Image(systemName: "music.note").foregroundStyle(.secondary))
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
    @ViewBuilder let art: () -> Art
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 12) {
            art()
                .frame(width: Self.artSide, height: Self.artSide)
            VStack(alignment: .leading, spacing: 2) {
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
        .padding(.vertical, 4)
    }
}

extension SettingsArtRow where Trailing == EmptyView {
    init(title: String, subtitle: String, @ViewBuilder art: @escaping () -> Art) {
        self.init(title: title, subtitle: subtitle, art: art) { EmptyView() }
    }
}

extension SettingsSongRow where Trailing == EmptyView {
    init(artwork: URL?, title: String, subtitle: String) {
        self.init(artwork: artwork, title: title, subtitle: subtitle) { EmptyView() }
    }
}

struct RowChevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
    }
}
