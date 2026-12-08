#if DEBUG
import CoreImage.CIFilterBuiltins
import Photos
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

struct SocialProfileCodeCard: View {
    let link: URL
    let person: SocialPerson
    let face: UIImage?
    let caption: String
    static let codeSide: CGFloat = 232
    static let faceSide: CGFloat = 50

    var body: some View {
        VStack(spacing: 2) {
            ZStack {
                if let code = ProfileQR.image(link.absoluteString, pixels: Self.codeSide * 3) {
                    Image(uiImage: code)
                        .interpolation(.none)
                        .resizable()
                        .frame(width: Self.codeSide, height: Self.codeSide)
                        .accessibilityLabel("QR code for \(person.name)")
                }
                middle
                    .padding(5)
                    .background(Circle().fill(.white))
            }
            Text(person.name)
                .font(.title2.weight(.heavy))
                .foregroundStyle(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.top, 12)
            Text(caption)
                .font(.subheadline)
                .foregroundStyle(.black.opacity(0.55))
        }
        .padding(.horizontal, 20)
        .padding(.top, 22)
        .padding(.bottom, 18)
        .frame(width: Self.codeSide + 60)
        .background(RoundedRectangle(cornerRadius: 32, style: .continuous).fill(.white))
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

struct SocialProfileCodeSheet: View {
    let id: String
    @State private var person: SocialPerson
    @ObservedObject private var account = CreateService.shared
    @State private var face: UIImage?
    @State private var copied = false
    @State private var saved = false
    @State private var saveProblem = false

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
                VStack(spacing: 12) {
                    SocialProfileCodeCard(link: link, person: person, face: face, caption: caption)
                    Text(BackroomLink.shortText(link))
                        .font(.footnote)
                        .foregroundStyle(Palette.secondaryText)
                    HStack(alignment: .top, spacing: 30) {
                        action(copied ? "Copied" : "Copy Link", icon: copied ? "checkmark" : "link") { copy(link) }
                        action(saved ? "Saved" : "Save Image", icon: saved ? "checkmark" : "square.and.arrow.down") { save(link) }
                        action("More", icon: "ellipsis") { ShareKit.present([link]) }
                    }
                    .padding(.top, 14)
                }
                .padding(.top, 36)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            } else {
                ContentUnavailableView("No link for this profile", icon: "qrcode",
                                       description: Text("Sign in on the Create tab first."))
            }
        }
        .alert("Couldn't save the image", isPresented: $saveProblem) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Let Backroom add photos in Settings, then try again.")
        }
        .task(id: id) { await refresh() }
        .tint(nil)
        .sheetHeights([.large])
        .preferredColorScheme(.dark)
    }

    private func action(_ title: String, icon: String, run: @escaping () -> Void) -> some View {
        Button(action: run) {
            VStack(spacing: 8) {
                Image(icon: icon)
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .glassEffect(.regular.interactive(), in: .circle)
                Text(title)
                    .font(.footnote)
                    .foregroundStyle(.white)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func refresh() async {
        if let fresh = try? await account.socialProfile(id) {
            person = SocialPerson(name: fresh.name, color: person.color, live: fresh, avatarPath: fresh.avatarPath)
        }
        face = await AvatarPicture.load(person.avatarPath, side: SocialProfileCodeCard.faceSide)
    }

    private func copy(_ link: URL) {
        UIPasteboard.general.url = link
        Haptics.success()
        copied = true
    }

    private func save(_ link: URL) {
        let card = SocialProfileCodeCard(link: link, person: person, face: face, caption: caption)
            .padding(28)
            .background(Color.black)
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        guard let png = renderer.uiImage?.pngData() else {
            saveProblem = true
            return
        }
        Task {
            if await ProfileCodePhotos.add(png) {
                Haptics.success()
                saved = true
            } else {
                saveProblem = true
            }
        }
    }
}

enum ProfileCodePhotos {
    static func add(_ png: Data) async -> Bool {
        let access = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard access == .authorized || access == .limited else { return false }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetCreationRequest.forAsset().addResource(with: .photo, data: png, options: nil)
            }
            return true
        } catch {
            return false
        }
    }
}

@MainActor
final class SocialLinkOpener: ObservableObject {
    static let shared = SocialLinkOpener()
    @Published var opened: OpenedProfile?

    struct OpenedProfile: Identifiable, Equatable {
        let id: String
    }

    func open(_ url: URL) -> Bool {
        guard let id = BackroomLink.profileID(from: url) else { return false }
        NowPlayingClose.now()
        opened = OpenedProfile(id: id)
        return true
    }
}

struct SocialLinkSheet: ViewModifier {
    @ObservedObject private var opener = SocialLinkOpener.shared

    func body(content: Content) -> some View {
        content.sheet(item: $opener.opened) { SocialLinkProfile(id: $0.id) }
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
