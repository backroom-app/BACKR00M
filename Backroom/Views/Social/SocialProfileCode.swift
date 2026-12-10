#if DEBUG
import CoreImage.CIFilterBuiltins
import SwiftUI
import UIKit

enum ProfileQR {
    static func image(_ text: String, pixels: CGFloat) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = "H"
        guard let code = filter.outputImage, code.extent.width > 0 else { return nil }
        let factor = max(1, (pixels / code.extent.width).rounded(.up))
        let scaled = code.transformed(by: CGAffineTransform(scaleX: factor, y: factor))
        guard let drawn = CIContext().createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: drawn)
    }
}

struct SocialShareProfileButton: View {
    let id: String
    let person: SocialPerson
    @State private var shown = false

    var body: some View {
        TopBarButton(systemName: "qrcode", label: "Share profile") { shown = true }
            .sheet(isPresented: $shown) { SocialProfileCodeSheet(id: id, person: person) }
    }
}

struct BackroomCodeCard<Middle: View>: View {
    let link: URL
    let title: String
    let caption: String
    let label: String
    @ViewBuilder let middle: Middle
    static var codeSide: CGFloat { 280 }
    static var width: CGFloat { codeSide + 52 }

    var body: some View {
        VStack(spacing: Design.Space.xxs) {
            ZStack {
                if let code = ProfileQR.image(link.absoluteString, pixels: Self.codeSide * 3) {
                    Image(uiImage: code)
                        .interpolation(.none)
                        .resizable()
                        .frame(width: Self.codeSide, height: Self.codeSide)
                        .accessibilityLabel(label)
                }
                middle
            }
            Text(title)
                .font(.title2.weight(.heavy))
                .foregroundStyle(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.top, Design.Space.l)
            Text(caption)
                .font(.subheadline)
                .foregroundStyle(.black.opacity(0.55))
                .lineLimit(1)
        }
        .padding(.horizontal, Design.Social.codeCardInset)
        .padding(.top, Design.Social.codeCardInset)
        .padding(.bottom, Design.Social.codeCardBottom)
        .frame(width: Self.width)
        .background(RoundedRectangle(cornerRadius: Design.Social.codeCardCorner, style: .continuous).fill(.white))
    }
}

struct SocialProfileCodeCard: View {
    let link: URL
    let person: SocialPerson
    let face: UIImage?
    let caption: String
    static let faceSide: CGFloat = Design.Social.codeFaceSide

    var body: some View {
        BackroomCodeCard(link: link, title: person.name, caption: caption, label: "QR code for \(person.name)") {
            middle
                .padding(Design.Space.s)
                .background(Circle().fill(.white))
        }
    }

    @ViewBuilder private var middle: some View {
        if let face {
            Image(uiImage: face)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: Self.faceSide, height: Self.faceSide)
                .clipShape(Circle())
        } else {
            Circle()
                .fill(person.color.gradient)
                .frame(width: Self.faceSide, height: Self.faceSide)
                .overlay(
                    Text(String(person.name.prefix(1)))
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                )
        }
    }
}

struct BackroomCodeSheetBody<Card: View>: View {
    let link: URL
    let label: String
    @ViewBuilder let card: Card
    let share: () -> Void

    var body: some View {
        VStack(spacing: Design.Social.codeSheetGap) {
            card
            SocialLinkBar(link: link, label: label) {
                UIPasteboard.general.url = link
                Haptics.success()
            }
            .frame(width: BackroomCodeCard<EmptyView>.width)
            Button(action: share) {
                Label("Share", icon: "square.and.arrow.up")
            }
            .buttonStyle(.glassPill)
            .frame(width: BackroomCodeCard<EmptyView>.width)
            .padding(.top, Design.Space.xs)
        }
    }
}

@MainActor
enum BackroomCodeImage {
    static func share(_ card: some View, link: URL) {
        let renderer = ImageRenderer(content: card.padding(Design.Social.codeExportInset).background(Color.black))
        renderer.scale = 3
        if let image = renderer.uiImage {
            ShareKit.present(image: image, link: link)
        } else {
            ShareKit.present([link])
        }
    }
}

struct SocialProfileCodeSheet: View {
    let id: String
    @State private var person: SocialPerson
    @ObservedObject private var account = CreateService.shared
    @State private var face: UIImage?
    @State private var height: CGFloat = 640

    init(id: String, person: SocialPerson) {
        self.id = id
        _person = State(initialValue: person)
    }

    private var caption: String {
        id == account.socialUserID ? "Scan to add me on Backroom" : "Scan to see \(person.firstName) on Backroom"
    }

    var body: some View {
        Group {
            if let link = BackroomLink.profile(id) {
                BackroomCodeSheetBody(link: link, label: "Profile link") {
                    SocialProfileCodeCard(link: link, person: person, face: face, caption: caption)
                } share: {
                    BackroomCodeImage.share(SocialProfileCodeCard(link: link, person: person, face: face, caption: caption),
                                            link: link)
                }
                .padding(.top, Design.Space.xxxl)
                .padding(.bottom, Design.Space.l)
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
            } else {
                ContentUnavailableView("No link for this profile", icon: "qrcode",
                                       description: Text("Sign in on the Create tab first."))
            }
        }
        .task(id: id) { await refresh() }
        .tint(nil)
        .sheetHeights([.height(height)])
        .preferredColorScheme(.dark)
    }

    private func refresh() async {
        if let fresh = try? await account.socialProfile(id) {
            person = SocialPerson(name: fresh.name, color: person.color, live: fresh, avatarPath: fresh.avatarPath)
        }
        face = await AvatarPicture.load(person.avatarPath, side: SocialProfileCodeCard.faceSide)
    }
}

struct SocialLinkBar: View {
    let link: URL
    let label: String
    let copy: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button(action: copy) {
            HStack(spacing: Design.Social.linkBarGap) {
                Image(icon: "link")
                    .font(.footnote)
                Text(BackroomLink.text(link))
                    .font(.footnote)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, Design.Social.linkBarInset)
            .frame(maxWidth: .infinity, minHeight: Design.Control.tap)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .capsule)
        .contextMenu {
            Button("Open Link", icon: "safari") { openURL(link) }
            Button("Copy Link", icon: "doc.on.doc", action: copy)
            ShareLink(item: link) { Label("Share…", icon: "square.and.arrow.up") }
        }
        .accessibilityLabel(label)
        .accessibilityHint("Copies the link. Touch and hold for more.")
    }
}

@MainActor
final class SocialLinkOpener: ObservableObject {
    static let shared = SocialLinkOpener()
    @Published var opened: OpenedProfile?

    struct OpenedProfile: Identifiable, Equatable {
        let id: String
    }

    @Published var songMissing = false

    func open(_ url: URL) -> Bool {
        if let song = BackroomLink.songID(from: url) {
            Task { await play(song) }
            return true
        }
        guard let id = BackroomLink.profileID(from: url) else { return false }
        NowPlayingClose.now()
        opened = OpenedProfile(id: id)
        return true
    }

    private func play(_ id: String) async {
        guard let item = await ITunesProvider.song(id: id) else {
            songMissing = true
            return
        }
        SocialPlay.play(item)
    }
}

struct SocialLinkSheet: ViewModifier {
    @ObservedObject private var opener = SocialLinkOpener.shared

    func body(content: Content) -> some View {
        content
            .sheet(item: $opener.opened) { SocialLinkProfile(id: $0.id) }
            .alert("Couldn't find this song", isPresented: $opener.songMissing) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Check your connection, or ask your friend to send the link again.")
            }
    }
}

struct SocialLinkProfile: View {
    let id: String
    @ObservedObject private var account = CreateService.shared
    @State private var person: SocialFriends.Person?
    @State private var looked = false
    @State private var unreachable = false

    var body: some View {
        NavigationStack {
            page
        }
        .tint(nil)
        .task(id: account.socialUserID) { await look() }
        .sheetHeights([.large])
        .preferredColorScheme(.dark)
    }

    @ViewBuilder private var page: some View {
        if account.socialUserID == nil {
            ContentUnavailableView("Sign in to add friends", icon: "person.2",
                                   description: Text("Sign in on the Create tab first, then open the link again."))
        } else if id == account.socialUserID {
            SocialMyProfile()
        } else if let person {
            SocialProfilePage(profile: SocialProfile(live: person))
        } else if unreachable {
            ContentUnavailableView("Couldn't reach Social", icon: "wifi.exclamationmark",
                                   description: Text("Check your connection, then open the link again."))
        } else if looked {
            ContentUnavailableView("Profile not found", icon: "person.crop.circle.badge.questionmark",
                                   description: Text("This account may have been deleted."))
        } else {
            ProgressView()
        }
    }

    private func look() async {
        guard let me = account.socialUserID, me != id else { return }
        do {
            person = try await account.socialProfile(id)
            unreachable = false
        } catch {
            unreachable = true
        }
        looked = true
    }
}
#endif
