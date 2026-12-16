import SwiftUI

enum ButtonKind: CaseIterable {
    case primary
    case secondary
    case destructive
    case floating
    case split

    var usesAccent: Bool {
        switch self {
        case .primary, .floating: true
        case .secondary, .destructive, .split: false
        }
    }

    var use: String {
        switch self {
        case .primary: "The main action on a screen, filled with the accent color (.universal, .universalCompact)"
        case .secondary: "Every other action: plain glass, like the lyric screen (.glassPill, .glassPillCompact)"
        case .destructive: "Actions that delete or can't be undone, in red (DestructiveButton)"
        case .floating: "An action that stays on screen while the page scrolls (.floatingUniversalButton)"
        case .split: "Two actions side by side at equal width, like Play and Shuffle (SplitButton)"
        }
    }
}

struct KindButton: View {
    let title: String
    var kind: ButtonKind = .primary
    let action: () -> Void

    init(_ title: String, kind: ButtonKind = .primary, action: @escaping () -> Void) {
        self.title = title
        self.kind = kind
        self.action = action
    }

    var body: some View {
        switch kind {
        case .primary, .floating:
            Button(action: action) { Text(title) }
                .buttonStyle(.universal)
        case .secondary, .split:
            Button(action: action) { Text(title) }
                .buttonStyle(.glassPill)
        case .destructive:
            DestructiveButton(title, action: action)
        }
    }
}

struct SplitButtonHalf {
    let title: String
    let icon: String
    let action: () -> Void
}

struct SplitButton: View {
    let left: SplitButtonHalf
    let right: SplitButtonHalf

    static func playShuffle(onPlay: @escaping () -> Void, onShuffle: @escaping () -> Void) -> SplitButton {
        SplitButton(left: SplitButtonHalf(title: "Play", icon: "play.fill", action: onPlay),
                    right: SplitButtonHalf(title: "Shuffle", icon: "shuffle", action: onShuffle))
    }

    var body: some View {
        HStack(spacing: Design.List.artToText) {
            half(left)
            half(right)
        }
    }

    private func half(_ half: SplitButtonHalf) -> some View {
        Button(action: half.action) {
            Label(half.title, icon: half.icon)
        }
        .buttonStyle(.glassPill)
    }
}
