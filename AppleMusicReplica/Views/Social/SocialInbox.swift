#if DEBUG
import SwiftUI

struct SocialInbox: View {
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                SocialRecapCard(recap: SocialSample.recap)
                ForEach(SocialSample.reactionDays) { day in
                    Text(day.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.secondaryText)
                        .padding(.horizontal, TileGrid.inset)
                        .padding(.top, 16)
                        .padding(.bottom, 4)
                    ForEach(day.reactions) { SocialReactionRow(reaction: $0) }
                }
            }
        }
        .background(Color.black)
    }
}

struct SocialRecapCard: View {
    let recap: SocialRecap

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
        HStack(spacing: 14) {
            SocialCover(song: recap.song, side: 64)
                .blur(radius: 8)
            VStack(alignment: .leading, spacing: 2) {
                Text(recap.days)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(recap.song.colors.last ?? .white)
                Text("Your week is ready")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(.white)
                Text("See your album of the week")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.75))
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.75))
        }
        .padding(14)
        .background(shape.fill(recap.song.colors.first ?? .black))
        .clipShape(shape)
        .padding(.horizontal, TileGrid.inset)
        .padding(.top, 6)
        .contentShape(Rectangle())
    }
}

struct SocialReactionRow: View {
    let reaction: SocialReaction
    static let cover: CGFloat = 58

    var body: some View {
        HStack(spacing: 12) {
            SocialAvatar(person: reaction.person, side: 44)
            VStack(alignment: .leading, spacing: 2) {
                (Text(reaction.person.firstName).bold() + Text(" reacted to your listen"))
                    .font(.body)
                    .foregroundStyle(.white)
                Text("\(reaction.song.title) · \(reaction.time)")
                    .font(.footnote)
                    .foregroundStyle(Palette.secondaryText)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            SocialCover(song: reaction.song, side: Self.cover)
                .overlay { SocialStampView(stamp: reaction.stamp, font: .title) }
        }
        .padding(.horizontal, TileGrid.inset)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}
#endif
