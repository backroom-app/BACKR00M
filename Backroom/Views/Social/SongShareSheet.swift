#if DEBUG
import SwiftUI
import UIKit

struct SongShareSheet: View {
    let item: MediaItem
    let close: () -> Void
    @ObservedObject private var account = CreateService.shared
    @State private var people: [SocialPerson] = []
    @State private var loaded = false
    @State private var picked: [String] = []
    @State private var draft = ""
    @State private var showsCode = false
    @State private var copied = false
    @State private var cover: UIImage?
    @FocusState private var typing: Bool

    private var link: URL? { ShareKit.songLink(item) }

    var body: some View {
        Group {
            if showsCode, let link {
                BackroomCodeSheetBody(link: link, label: "Song link") {
                    SongCodeCard(link: link, item: item, cover: cover)
                } share: {
                    BackroomCodeImage.share(SongCodeCard(link: link, item: item, cover: cover), link: link)
                }
                .padding(.top, Design.Space.xxxl)
            } else {
                send
            }
        }
        .padding(.bottom, Design.Space.l)
        .frame(maxWidth: .infinity)
        .fixedSize(horizontal: false, vertical: true)
        .task(id: account.socialUserID) { await loadPeople() }
        .task { cover = await CoverPicture.load(item.artworkURL, side: SongCodeCard.coverSide) }
        .tint(nil)
        .preferredColorScheme(.dark)
    }

    private var send: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.horizontal, Design.Page.side)
                .padding(.top, Design.Space.xxxl)
            Text("Send to")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Palette.secondaryText)
                .padding(.horizontal, Design.Page.side)
                .padding(.top, Design.Space.xxl)
                .padding(.bottom, Design.Space.ml)
            faces
            if picked.isEmpty {
                tiles
                    .padding(.horizontal, Design.Page.side)
                    .padding(.top, Design.Social.songShareTilesTop)
            } else {
                SocialComposer(placeholder: "Add a message", draft: $draft, send: sendNow)
                    .focused($typing)
                    .padding(.horizontal, Design.Page.side)
                    .padding(.top, Design.Social.songShareComposerTop)
            }
        }
    }

    private var header: some View {
        HStack(spacing: Design.Space.l) {
            ArtworkView(url: item.artworkURL, size: 52)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(item.artistName)
                    .font(.subheadline)
                    .foregroundStyle(Palette.secondaryText)
                    .lineLimit(1)
            }
        }
    }

    @ViewBuilder private var faces: some View {
        if people.isEmpty {
            Text(loaded ? "Add friends in Social to send songs here." : " ")
                .font(.subheadline)
                .foregroundStyle(Palette.secondaryText)
                .padding(.horizontal, Design.Page.side)
                .frame(minHeight: Design.Social.songShareFacesMinHeight, alignment: .center)
        } else {
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: Design.Social.songShareFaceGap) {
                    ForEach(people) { person in
                        Button { toggle(person) } label: {
                            SongSendFace(person: person, picked: picked.contains(person.id))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(person.name)
                        .accessibilityAddTraits(picked.contains(person.id) ? .isSelected : [])
                    }
                }
                .padding(.horizontal, Design.Page.side)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var tiles: some View {
        HStack(spacing: Design.Space.ml) {
            if let link {
                BackroomShareTile(title: copied ? "Copied" : "Copy Link", icon: copied ? "checkmark" : "link") {
                    UIPasteboard.general.url = link
                    Haptics.success()
                    copied = true
                }
                BackroomShareTile(title: "QR Code", icon: "qrcode") { showsCode = true }
            }
            BackroomShareTile(title: "Other Apps", icon: "square.and.arrow.up") {
                ShareKit.present(ShareKit.items(for: item))
            }
        }
    }

    private func toggle(_ person: SocialPerson) {
        if let at = picked.firstIndex(of: person.id) {
            picked.remove(at: at)
        } else {
            picked.append(person.id)
        }
        typing = !picked.isEmpty
    }

    private func sendNow() {
        let chosen = picked.compactMap { id in people.first { $0.id == id } }
        guard !chosen.isEmpty else { return }
        SongOutbox.shared.send(item, to: chosen, text: draft.trimmingCharacters(in: .whitespacesAndNewlines))
        Haptics.success()
        close()
    }

    private func loadPeople() async {
        guard let me = account.socialUserID else {
            people = SocialSample.friends.sorted { $0.name < $1.name }
            loaded = true
            return
        }
        do {
            let rows = try await account.friendships()
            let friends = SocialFriends.others(me: me, in: rows)
                .filter { SocialFriends.state(of: $0, me: me, in: rows) == .friends }
            let found = try await friends.isEmpty ? [] : account.people(ids: friends)
            people = found
                .map { SocialPerson(name: $0.name, color: SocialSample.me.color, live: $0, avatarPath: $0.avatarPath) }
                .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        } catch {
            people = []
        }
        loaded = true
    }
}

struct SongSendFace: View {
    let person: SocialPerson
    let picked: Bool
    static let side: CGFloat = Design.Social.songSendFaceSide

    var body: some View {
        VStack(spacing: Design.Space.s) {
            SocialAvatar(person: person, side: Self.side)
                .overlay(alignment: .bottomTrailing) {
                    if picked {
                        Image(icon: "checkmark")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: Design.Social.songSendFaceBadgeSide, height: Design.Social.songSendFaceBadgeSide)
                            .background(Circle().fill(ModSettings.accent))
                            .overlay(Circle().stroke(.black, lineWidth: 2))
                            .offset(x: 2, y: 2)
                    }
                }
            Text(person.firstName)
                .font(.caption.weight(picked ? .semibold : .regular))
                .foregroundStyle(picked ? .white : Palette.secondaryText)
                .lineLimit(1)
        }
        .frame(width: Self.side + 8)
        .contentShape(Rectangle())
    }
}

struct BackroomShareTile: View {
    let title: String
    let icon: String
    let run: () -> Void

    var body: some View {
        Button(action: run) {
            VStack(spacing: Design.Social.backroomShareTileGap) {
                Image(icon: icon)
                    .font(.title3)
                Text(title)
                    .font(.footnote.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: Design.Social.backroomShareTileMinHeight)
            .contentShape(.rect(cornerRadius: Design.Social.backroomShareTileCorner, style: .continuous))
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: Design.Social.backroomShareTileCorner, style: .continuous))
    }
}

struct SongCodeCard: View {
    let link: URL
    let item: MediaItem
    let cover: UIImage?
    static let coverSide: CGFloat = Design.Social.songCodeCardCoverSide

    var body: some View {
        BackroomCodeCard(link: link, title: item.title, caption: item.artistName,
                         label: "QR code for \(item.title)") {
            Group {
                if let cover {
                    Image(uiImage: cover)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Palette.controlBackground
                }
            }
            .picture(Self.coverSide, .inCard(corner: Design.Corner.card, inset: Design.Space.s))
            .padding(Design.Space.s)
            .background(RoundedRectangle(cornerRadius: Design.Corner.card, style: .continuous).fill(.white))
        }
    }
}

enum CoverPicture {
    @MainActor
    static func load(_ url: URL?, side: CGFloat) async -> UIImage? {
        guard let url else { return nil }
        let pixels = ArtworkCache.pixels(for: side)
        if url.isFileURL { return await ArtworkView.resolvedFileImage(url, maxPixel: CGFloat(pixels)) }
        if !ArtworkCache.shared.isCached(url, minPixels: pixels) {
            await ArtworkCache.shared.remember(url, pixels: pixels)
        }
        return ArtworkCache.shared.image(for: url)
    }
}

@MainActor
final class SongOutbox: ObservableObject {
    static let shared = SongOutbox()
    @Published private(set) var sent: [String: [SocialMessage]] = [:]

    func send(_ item: MediaItem, to people: [SocialPerson], text: String) {
        for person in people {
            sent[person.id, default: []].append(SocialMessage(fromMe: true, text: text, time: "now", song: item))
        }
    }

    func messages(for person: SocialPerson) -> [SocialMessage] {
        sent[person.id] ?? []
    }
}

struct SocialSentSongCard: View {
    let item: MediaItem

    var body: some View {
        HStack(spacing: Design.Space.ml) {
            ArtworkView(url: item.artworkURL, size: Design.Social.sentSongArt,
                        fit: .inCard(corner: Design.Social.socialSentSongCorner, inset: Design.Space.m))
                .songLoading(item.id)
            VStack(alignment: .leading, spacing: Design.Social.socialSentSongTextGap) {
                TileLabel(text: item.title, font: .subheadline.weight(.semibold), color: .white)
                TileLabel(text: item.artistName, font: .caption, color: .white.opacity(0.75))
            }
            Image(icon: "play.fill")
                .font(.footnote)
                .foregroundStyle(.black)
                .frame(width: Design.Social.socialSentSongPlaySide, height: Design.Social.socialSentSongPlaySide)
                .background(Circle().fill(.white))
        }
        .padding(Design.Space.m)
        .frame(maxWidth: Design.Social.socialSentSongMaxWidth)
        .glassEffect(.regular.tint(.white.opacity(0.18)).interactive(), in: .rect(cornerRadius: corner, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.title), \(item.artistName)")
        .accessibilityHint("Plays the song.")
    }

    private var corner: CGFloat {
        guard CornerLook.shared.snug else { return Design.Social.socialSentSongCorner }
        return Picture.nest(Design.Social.sentSongArt, .alone, padding: Design.Space.m, container: Design.Social.socialSentSongCorner).container
    }
}
#endif
