import SwiftUI

private struct DissolveLook: ViewModifier {
    let hidden: Bool
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        let look = Dissolve.look(hidden: hidden, reduceMotion: reduceMotion)
        content
            .opacity(look.opacity)
            .scaleEffect(look.scale)
            .blur(radius: look.blur)
    }
}

extension View {
    func dissolved(_ hidden: Bool, reduceMotion: Bool) -> some View {
        modifier(DissolveLook(hidden: hidden, reduceMotion: reduceMotion))
    }
}

extension AnyTransition {
    static func dissolve(reduceMotion: Bool) -> AnyTransition {
        .modifier(active: DissolveLook(hidden: true, reduceMotion: reduceMotion),
                  identity: DissolveLook(hidden: false, reduceMotion: reduceMotion))
    }
}

extension Animation {
    static var dissolve: Animation { .easeOut(duration: Dissolve.appearSeconds) }
}
