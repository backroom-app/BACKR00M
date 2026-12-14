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

    private static let side = Design.Social.pictureOpenSide
    private static let dim = 0.85
    @State private var shown: Shown?

    func body(content: Content) -> some View {
        content
            .environment(\.socialPictureOpen) { person, from in
                withAnimation(.spring(PageSwipeLanding.settleSpring)) { shown = Shown(person: person, from: from) }
            }
            .overlay {
                GeometryReader { proxy in
                    opened(in: proxy.frame(in: .global))
                }
                .ignoresSafeArea()
                .allowsHitTesting(shown != nil)
            }
    }

    private func opened(in page: CGRect) -> some View {
        ZStack {
            if let shown {
                Color.black.opacity(Self.dim)
                    .transition(.opacity)
                picture(shown, in: page)
            }
        }
        .frame(width: page.width, height: page.height)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(PageSwipeLanding.settleSpring)) { shown = nil }
        }
    }

    private func picture(_ shown: Shown, in page: CGRect) -> some View {
        let side = Self.side
        let still = PictureFlight(scale: 1, shift: .zero)
        let start = shown.from.isNull ? still : PictureFlight(scale: shown.from.width / side,
                                                               shift: CGSize(width: shown.from.midX - page.midX, height: shown.from.midY - page.midY))
        return SocialAvatar(person: shown.person, side: Design.Social.pictureOpenSide)
            .transition(.modifier(active: start, identity: still))
    }
}

private struct PictureFlight: ViewModifier {
    let scale: CGFloat
    let shift: CGSize

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .offset(shift)
    }
}
#endif
