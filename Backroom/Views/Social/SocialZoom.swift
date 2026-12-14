#if DEBUG
import SwiftUI

extension EnvironmentValues {
    @Entry var socialZoom: AlbumZoomGrid?
}

enum SocialZoom {
    static func anchor(_ person: SocialPerson) -> String {
        "social-profile-" + person.id
    }
}

extension View {
    func socialZoomAnchor(_ person: SocialPerson, side: CGFloat) -> some View {
        modifier(SocialZoomAnchor(person: person, side: side))
    }

    func opensProfileWithZoom(_ person: SocialPerson, page: SocialPage) -> some View {
        modifier(SocialZoomOpen(person: person, page: page))
    }
}

private struct SocialZoomAnchor: ViewModifier {
    let person: SocialPerson
    let side: CGFloat
    @Environment(\.socialZoom) private var zoom

    func body(content: Content) -> some View {
        content.albumZoomAnchor(id: SocialZoom.anchor(person), in: zoom, side: side)
    }
}

private struct SocialZoomOpen: ViewModifier {
    let person: SocialPerson
    let page: SocialPage
    @Environment(\.socialZoom) private var zoom
    @Environment(\.socialPush) private var push

    func body(content: Content) -> some View {
        content
            .overlay {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture(perform: open)
            }
            .accessibilityAddTraits(.isButton)
    }

    private func open() {
        guard let zoom, zoom.canCover else { return push(page) }
        zoom.open(id: SocialZoom.anchor(person), title: person.name, page: SocialPageHost(page: page))
    }
}
#endif
