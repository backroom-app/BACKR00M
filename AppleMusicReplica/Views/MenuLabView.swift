import SwiftUI

/// Hidden rendering lab for the menu-slider investigation, shown only with
/// the `-AMR-menu-lab` launch argument (used by the MenuLabUITests suite —
/// inert otherwise, same convention as the other headless hooks). It hosts
/// the exact production menu content (`SpeedPitchMenuContent`) in a plain
/// `Menu` and in a `contextMenu`, so a UI test can open each and screenshot
/// what iOS actually draws — no tapping through the player, no audio needed.
struct MenuLabView: View {
    var body: some View {
        VStack(spacing: 60) {
            Menu {
                SpeedPitchMenuContent()
            } label: {
                Text("Open Speed Menu")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 16)
                    .background(Capsule().fill(.white.opacity(0.15)))
                    .accessibilityIdentifier("menulab.menuButton")
            }
            Text("context menu target")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 16)
                .background(Capsule().fill(.white.opacity(0.15)))
                .accessibilityIdentifier("menulab.contextTarget")
                .contextMenu {
                    SpeedPitchMenuContent()
                }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}
