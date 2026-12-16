#if DEBUG
import SwiftUI

extension EnvironmentValues {
    @Entry var socialPictureOpen: (@MainActor (SocialPerson, CGRect) -> Void)?
}

extension View {
    func picturesOpen() -> some View {
        modifier(SocialPicturesOpen())
    }

    func opensPicture(_ person: SocialPerson) -> some View {
        modifier(SocialPictureTap(person: person))
    }
}

private struct SocialPictureTap: ViewModifier {
    let person: SocialPerson
    @Environment(\.socialPictureOpen) private var open
    @State private var frame: CGRect = .null

    func body(content: Content) -> some View {
        if let open {
            content
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame = $0 }
                .contentShape(Rectangle())
                .onTapGesture { open(person, frame) }
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel("Show \(person.name)'s picture")
        } else {
            content
        }
    }
}

private struct SocialPicturesOpen: ViewModifier {
    private struct Shown: Equatable {
        let person: SocialPerson
        let from: CGRect
    }

    private static let dim = 0.85
    @State private var shown: Shown?
    @State private var grown = false

    func body(content: Content) -> some View {
        content
            .environment(\.socialPictureOpen) { person, from in
                grown = false
                shown = Shown(person: person, from: from)
                Task { @MainActor in
                    withAnimation(.spring(PageSwipeLanding.settleSpring)) { grown = true }
                }
            }
            .overlay {
                GeometryReader { proxy in
                    if let shown {
                        opened(shown, in: proxy.frame(in: .global))
                    }
                }
                .ignoresSafeArea()
                .allowsHitTesting(shown != nil)
            }
    }

    private func opened(_ shown: Shown, in page: CGRect) -> some View {
        let from = shown.from.isNull ? CGRect(x: page.midX, y: page.midY, width: 0, height: 0) : shown.from
        let side = grown ? Design.Social.pictureOpenSide : from.width
        return ZStack {
            Color.black.opacity(grown ? Self.dim : 0)
            SocialAvatar(person: shown.person, side: side)
                .position(x: grown ? page.width / 2 : from.midX - page.minX,
                          y: grown ? page.height / 2 : from.midY - page.minY)
        }
        .frame(width: page.width, height: page.height)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(PageSwipeLanding.settleSpring)) {
                grown = false
            } completion: {
                self.shown = nil
            }
        }
    }
}
#endif
