import SwiftUI

struct ArtistEraTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.title2.bold())
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
    }
}

struct ArtistSectionHeader<Action: View>: View {
    let title: String
    let subtitle: String?
    @ViewBuilder let action: () -> Action

    var body: some View {
        VStack(alignment: .center, spacing: 10) {
            ArtistEraTitle(text: title)
            action()
            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Palette.secondaryText)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.top, 26)
        .padding(.bottom, 10)
    }
}
