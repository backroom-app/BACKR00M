#if DEBUG
import SwiftUI

struct SocialInbox: View {
    @State private var opened: SocialReaction?
    @State private var recapShown = false

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                Button { recapShown = true } label: { SocialRecapCard(recap: SocialSample.recap) }
                    .buttonStyle(.plain)
                ForEach(SocialSample.reactionDays) { day in
                    Text(day.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.secondaryText)
                        .padding(.horizontal, TileGrid.inset)
                        .padding(.top, Design.Space.xl)
                        .padding(.bottom, Design.Space.xs)
                    ForEach(day.reactions) { reaction in
                        Button { opened = reaction } label: { SocialReactionRow(reaction: reaction) }
                            .buttonStyle(.plain)
                    }
                }
            }
        }
        .background(Color.black)
        .sheet(item: $opened) { SocialReactionSheet(reaction: $0) }
        .fullScreenCover(isPresented: $recapShown) { SocialRecapReveal(recap: SocialSample.recap) }
    }
}

struct SocialReactionSheet: View {
    let reaction: SocialReaction
    @State private var replying = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Design.Space.xxl) {
                    Button { SocialPlay.play(reaction.song) } label: {
                        SocialCover(song: reaction.song, side: Design.Social.reactionSheetCover)
                            .overlay {
                                SocialStampView(stamp: reaction.stamp, font: .system(.largeTitle).width(.expanded))
                                    .scaleEffect(2)
                            }
                    }
                    .buttonStyle(.plain)
                    VStack(spacing: Design.Space.xxs) {
                        Text(reaction.song.title).font(.title3.weight(.bold)).foregroundStyle(.white)
                        Text("\(reaction.song.artist) · \(reaction.time)").font(.subheadline).foregroundStyle(Palette.secondaryText)
                    }
                    Button("Reply") { replying = true }
                        .buttonStyle(.glassPill)
                }
                .padding(.horizontal, TileGrid.inset)
                .padding(.vertical, Design.Space.l)
            }
            .scrollBounceBehavior(.basedOnSize)
            .navigationBarTitleDisplayMode(.inline)
            .hidesToolbarBackground()
            .toolbar {
                ToolbarItem(placement: .principal) {
                    SocialPersonTitle(person: reaction.person)
                        .opensProfile(reaction.person)
                }
            }
        }
        .tint(nil)
        .fittedSheetHeights()
        .preferredColorScheme(.dark)
        .sheet(isPresented: $replying) { SocialReplySheet(person: reaction.person, song: reaction.song) }
        .pushesSocialPagesFromSheet()
    }
}

struct SocialRecapCard: View {
    let recap: SocialRecap

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Design.Social.recapCorner, style: .continuous)
        HStack(spacing: Design.Social.coverTextGap) {
            SocialCover(song: recap.song, side: 64, fit: coverFit)
                .blur(radius: 8)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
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
            Image(icon: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.75))
        }
        .padding(Design.Social.recapInset)
        .background(shape.fill(recap.song.colors.first ?? .black))
        .clipShape(shape)
        .padding(.horizontal, TileGrid.inset)
        .padding(.top, Design.Space.s)
        .contentShape(Rectangle())
    }

    private var coverFit: PictureFit {
        guard CornerLook.shared.snug else { return .alone }
        return .nested(corner: Picture.nest(64, .alone, padding: Design.Social.recapInset, container: Design.Social.recapCorner).picture)
    }
}

struct SocialReactionRow: View {
    let reaction: SocialReaction
    static let cover: CGFloat = Design.Social.reactionCover

    var body: some View {
        HStack(spacing: Design.Space.l) {
            SocialAvatar(person: reaction.person, side: 44)
                .opensProfile(reaction.person)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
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
                .highPriorityGesture(TapGesture().onEnded { SocialPlay.play(reaction.song) })
        }
        .padding(.horizontal, TileGrid.inset)
        .padding(.vertical, Design.Space.m)
        .contentShape(Rectangle())
    }
}
#endif
