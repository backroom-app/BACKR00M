import SwiftUI

struct PictureCardLook: @unchecked Sendable {
    let name: String
    let side: CGFloat
    var spacing: CGFloat = 0
    var textGap: CGFloat = 0
    var title: Font?
    var subtitle: Font?
    var detail: Font?

    var nest: PictureNest { Picture.card(side) }
}

extension PictureCardLook {
    static let chips = PictureCardLook(name: "Song chips", side: Design.Card.chipArt,
                                       spacing: Design.Space.s,
                                       title: .footnote.weight(.medium))
    static let libraryTile = PictureCardLook(name: "Library tile, cover on a surface tinted toward it", side: Design.Card.libraryTileArt,
                                             spacing: Design.Space.m,
                                             title: .footnote.weight(.semibold))
    static let replied = PictureCardLook(name: "Chat card, replied", side: Design.Social.repliedArt,
                                         spacing: Design.Space.ml, textGap: Design.Social.repliedCardGap,
                                         title: .subheadline.weight(.semibold), subtitle: .caption)
    static let sentSong = PictureCardLook(name: "Chat card, sent song", side: Design.Social.sentSongArt,
                                          spacing: Design.Space.ml, textGap: Design.Social.socialSentSongTextGap,
                                          title: .subheadline.weight(.semibold), subtitle: .caption, detail: .footnote)
    static let historyRow = PictureCardLook(name: "List row, History", side: Design.Card.rowArt,
                                            spacing: Design.Space.l, textGap: Design.Space.xxs,
                                            title: .body, subtitle: .subheadline, detail: .caption)
    static let settingsRow = PictureCardLook(name: "List row, Settings, Archive, Trim, Album edit", side: Design.Card.rowArt,
                                             spacing: Design.Space.l, textGap: Design.Space.xxs,
                                             title: .body, subtitle: .footnote)
    static let versionRow = PictureCardLook(name: "List row, playlist versions", side: Design.Card.rowArt,
                                            spacing: Design.Space.l, textGap: Design.Space.xxs,
                                            title: .body, subtitle: .subheadline, detail: .body.weight(.semibold))
    static let account = PictureCardLook(name: "Account card", side: Design.Settings.accountAvatarSize,
                                         spacing: Design.Settings.accountGap, textGap: Design.Space.xxs,
                                         title: .title3, subtitle: .footnote)
    static let recap = PictureCardLook(name: "Recap card", side: Design.Card.recapArt,
                                       spacing: Design.Social.coverTextGap, textGap: Design.Space.xxs,
                                       title: .title3.weight(.heavy), subtitle: .footnote, detail: .footnote.weight(.semibold))
    static let statsHold = PictureCardLook(name: "Stats graph hold card", side: Design.Stats.graphCardCoverSize,
                                           spacing: Design.Stats.cardRowGap,
                                           title: .caption, subtitle: .caption2)
    static let songCode = PictureCardLook(name: "Song QR code center", side: Design.Social.songCodeCardCoverSide)
    static let profileCode = PictureCardLook(name: "Profile QR code center", side: Design.Social.codeFaceSide)
    static let duplicate = PictureCardLook(name: "Big card, Duplicate Finder", side: 0,
                                           spacing: Design.Space.s, textGap: Design.Space.s,
                                           title: .title2.weight(.semibold), subtitle: .subheadline, detail: .footnote)
}

@MainActor
enum CoverTint {
    static func fill(for url: URL?) -> PictureCardFill {
        guard let color = color(CoverColors.shared.shadeWarming(url)) else { return .glass }
        return .tintedGlass(color.opacity(Design.Card.libraryTileTint))
    }

    static func color(_ shade: CoverShade?) -> Color? {
        switch shade?.group {
        case .red: .red
        case .orange: .orange
        case .yellow: .yellow
        case .green: .green
        case .blue: .blue
        case .purple: .purple
        case .black, .gray, .white, nil: nil
        }
    }
}
