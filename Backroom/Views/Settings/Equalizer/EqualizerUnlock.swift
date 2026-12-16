import SwiftUI

@MainActor
enum EqualizerUnlock {
    static var unlocked: Bool { Equalizer.shared.unlocked }

    static func ask() {
        UnlockSheet.show(.feature(.equalizer))
    }
}

extension Equalizer {
    func change(_ change: (inout EQState) -> Void) {
        guard !update(change) else { return }
        EqualizerUnlock.ask()
    }
}

private struct UnlockToEdit: ViewModifier {
    func body(content: Content) -> some View {
        let unlocked = EqualizerUnlock.unlocked
        content
            .allowsHitTesting(unlocked)
            .overlay {
                if !unlocked {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { EqualizerUnlock.ask() }
                        .accessibilityAddTraits(.isButton)
                }
            }
    }
}

extension View {
    func unlockToEdit() -> some View {
        modifier(UnlockToEdit())
    }
}
