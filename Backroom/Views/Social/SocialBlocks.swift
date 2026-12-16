#if DEBUG
import SwiftUI

@MainActor
final class SocialBlockStore: ObservableObject {
    static let shared = SocialBlockStore()
    @Published private(set) var blocked: [BlockedPerson] = []

    private init() {}

    func hides(_ person: SocialPerson) -> Bool {
        SocialBlocks.hides(person: person.id, in: blocked)
    }

    func block(_ person: SocialPerson, id: String) {
        let row = BlockedPerson(id: id, displayName: person.name, avatarPath: person.avatarPath)
        let before = blocked
        withAnimation(.smooth) { blocked = SocialBlocks.adding(row, to: blocked) }
        Haptics.success()
        Toast.show("Blocked. You and \(name: person.firstName) can't see or message each other.", icon: "checkmark")
        guard SocialFriends.checkedID(id) != nil, CreateService.shared.isSignedIn else { return }
        Task {
            do {
                try await CreateService.shared.block(id)
            } catch {
                guard let notice = Notice.error(error) else { return }
                withAnimation(.smooth) { blocked = before }
                Toast.show(notice)
            }
        }
    }

    func unblock(_ person: BlockedPerson) {
        let before = blocked
        withAnimation(.smooth) { blocked = SocialBlocks.removing(person.id, from: blocked) }
        guard SocialFriends.checkedID(person.id) != nil, CreateService.shared.isSignedIn else { return }
        Task {
            do {
                try await CreateService.shared.unblock(person.id)
            } catch {
                guard let notice = Notice.error(error) else { return }
                withAnimation(.smooth) { blocked = before }
                Toast.show(notice)
            }
        }
    }

    func load() async {
        guard CreateService.shared.isSignedIn, let rows = try? await CreateService.shared.blockedPeople() else { return }
        blocked = rows + blocked.filter { SocialFriends.checkedID($0.id) == nil }
    }
}

struct SocialProfileMenu: View {
    let profile: SocialProfile
    @ObservedObject private var account = CreateService.shared
    @State private var rows: [SocialFriends.Friendship] = []
    @State private var removed = false
    @State private var sharing = false
    @State private var confirmingRemove = false
    @State private var confirmingBlock = false

    private var id: String { profile.liveID ?? profile.person.id }

    private var friends: Bool {
        guard !removed else { return false }
        guard let live = profile.liveID else { return profile.isFriend }
        guard let me = account.socialUserID else { return false }
        return SocialFriends.state(of: live, me: me, in: rows) == .friends
    }

    var body: some View {
        TopBarMenu(systemName: "ellipsis", label: "More") {
            ForEach(Array(ProfileMenu.sections(canShare: profile.liveID != nil, friends: friends).enumerated()),
                    id: \.offset) { index, section in
                if index > 0 { Divider() }
                ForEach(section, id: \.self) { item in
                    switch item {
                    case .share:
                        Button("Share Profile", menuIcon: "square.and.arrow.up") { sharing = true }
                    case .removeFriend:
                        Button("Remove Friend", menuIcon: "person.crop.circle.badge.minus", role: .destructive) {
                            confirmingRemove = true
                        }
                    case .block:
                        Button("Block", menuIcon: "minus", role: .destructive) { confirmingBlock = true }
                    case .report:
                        SocialReportMenu(person: profile.person, subject: "profile")
                    }
                }
            }
        }
        .socialProfileCode(isPresented: $sharing, id: profile.liveID, person: profile.person)
        .confirmationDialog("Remove \(profile.person.firstName) as a friend?", isPresented: $confirmingRemove,
                            titleVisibility: .visible) {
            Button("Remove Friend", role: .destructive) { removeFriend() }
        } message: {
            Text("You'll stop seeing each other's listening. You can add them again later.")
        }
        .confirmationDialog("Block \(profile.person.firstName)?", isPresented: $confirmingBlock,
                            titleVisibility: .visible) {
            Button("Block", role: .destructive) { SocialBlockStore.shared.block(profile.person, id: id) }
        } message: {
            Text("You won't see each other in Social and can't message each other. Unblock anytime in Settings › Social › Blocked.")
        }
        .task(id: account.socialUserID) {
            guard profile.liveID != nil, let fresh = try? await account.friendships() else { return }
            rows = fresh
        }
    }

    private func removeFriend() {
        guard let live = profile.liveID else {
            removed = true
            Haptics.success()
            return
        }
        Task {
            do {
                try await account.endFriendship(live)
                removed = true
                Haptics.success()
                if let fresh = try? await account.friendships() { rows = fresh }
            } catch {
                if let notice = Notice.error(error) { Toast.show(notice) }
            }
        }
    }
}

struct SocialBlockedPage: View {
    @ObservedObject private var store = SocialBlockStore.shared
    @State private var unblocking: BlockedPerson?

    var body: some View {
        List {
            if store.blocked.isEmpty {
                Text("No one is blocked.").foregroundStyle(Palette.secondaryText)
            }
            ForEach(store.blocked) { person in
                Button { unblocking = person } label: {
                    HStack(spacing: Design.Space.l) {
                        SocialAvatar(person: SocialPerson(name: person.name, color: ProfileColor.of(person.id).color,
                                                          avatarPath: person.avatarPath),
                                     side: Design.Social.mutualFace)
                        TileLabel(text: person.name, font: .body, color: .white)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .listBoxGap()
        .scrollContentBackground(.hidden)
        .navigationTitle("Blocked")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Unblock \(unblocking?.name ?? "")?", isPresented: Binding(get: { unblocking != nil }) { if !$0 { unblocking = nil } },
                            titleVisibility: .visible, presenting: unblocking) { person in
            Button("Unblock") { store.unblock(person) }
        } message: { _ in
            Text("You'll be able to see each other in Social again. Friendships ended by the block don't come back.")
        }
        .task { await store.load() }
    }
}
#endif
