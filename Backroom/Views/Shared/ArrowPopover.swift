import SwiftUI

extension View {
    /// The one look for every arrow popover (album description, audio quality,
    /// lyric meaning, lyric timing offset): same padding, Liquid Glass fill,
    /// dark scheme, and it stays a popover on iPhone instead of a sheet.
    /// Pass `padding: 0` when the content already pads itself (scrolling bodies).
    func arrowPopoverStyle(width: CGFloat? = nil, padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(width: width)
            .fixedSize(horizontal: false, vertical: width != nil)
            .glassPresentationBackground()
            .presentationCompactAdaptation(.popover)
            .preferredColorScheme(.dark)
            .coversBars()
    }

    func glassPresentationBackground() -> some View {
        presentationBackground { Rectangle().fill(.clear).glassEffect(.regular, in: .rect) }
    }

    func glassCard() -> some View {
        glassEffect(.regular, in: .rect(cornerRadius: Design.Shared.popoverGlassCorner, style: .continuous))
    }
}

struct PopoverStepButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .lineLimit(1)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Design.Shared.popoverStepPadY)
            .background(Capsule().fill(.white.opacity(configuration.isPressed ? 0.22 : 0.14)))
    }
}

enum PickList {
    static let pictureSide: CGFloat = Design.Shared.pickListPicture
}

struct PickListPopover<Item: Hashable, Picture: View>: View {
    let items: [Item]
    let name: (Item) -> String
    let caption: String
    @ViewBuilder let picture: (Item) -> Picture
    let onPick: (Item) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Design.Album.artistsPopoverRowGap) {
                ForEach(items, id: \.self) { item in
                    Button { onPick(item) } label: {
                        HStack(spacing: Design.Space.l) {
                            picture(item)
                            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                                TileLabel(text: name(item), font: .subheadline.weight(.semibold), color: .white)
                                Text(caption).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(Design.Space.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: Design.Album.popoverWidth)
        .frame(maxHeight: Design.Album.popoverMaxHeight)
        .foregroundStyle(.white)
        .tracking(0)
        .arrowPopoverStyle(padding: 0)
    }
}
