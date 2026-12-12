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
    @State private var draft = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            SheetBottomStack {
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
                    }
                    .padding(.horizontal, TileGrid.inset)
                    .padding(.vertical, Design.Space.l)
                }
                .scrollBounceBehavior(.basedOnSize)
            } footer: {
                SocialComposer(placeholder: "Reply to \(reaction.person.firstName)…", draft: $draft, send: send)
            }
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
        .pushesSocialPagesFromSheet()
    }

    private func send() {
        guard !draft.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        Haptics.success()
        dismiss()
    }
}

struct SocialRecapCard: View {
    let recap: SocialRecap

    var body: some View {
        PictureCard(look: .recap, fill: .color(recap.song.colors.first ?? .black)) {
            SocialCover(song: recap.song, side: PictureCardLook.recap.side, fit: .card)
                .blur(radius: 8)
        } content: {
            VStack(alignment: .leading, spacing: PictureCardLook.recap.textGap) {
                Text(recap.days)
                    .font(PictureCardLook.recap.detail)
                    .foregroundStyle(recap.song.colors.last ?? .white)
                Text("Your week is ready")
                    .font(PictureCardLook.recap.title)
                    .foregroundStyle(.white)
                Text("See your album of the week")
                    .font(PictureCardLook.recap.subtitle)
                    .foregroundStyle(.white.opacity(0.75))
            }
            Spacer(minLength: 8)
            Image(icon: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.75))
        }
        .padding(.horizontal, TileGrid.inset)
        .padding(.top, Design.Space.s)
        .contentShape(Rectangle())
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
        }
        .padding(.horizontal, TileGrid.inset)
        .padding(.vertical, Design.Space.m)
        .contentShape(Rectangle())
    }
}
#endif
