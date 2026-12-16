#if DEBUG
import Combine
import SwiftUI

enum FriendSymbol {
    static func icon(_ state: SocialFriends.State) -> String {
        switch state {
        case .none, .incoming: "person.badge.plus"
        case .requested: "person.badge.clock"
        case .friends: "person.fill.checkmark"
        }
    }

    static func label(_ state: SocialFriends.State) -> String {
        switch state {
        case .none: "Add Friend"
        case .incoming: "Accept Friend Request"
        case .requested: "Requested, tap to cancel"
        case .friends: "Friends"
        }
    }
}

struct SocialIcon: View {
    let icon: String

    var body: some View {
        Image(icon: icon)
            .font(.body.weight(.semibold))
            .foregroundStyle(.white)
            .frame(width: Design.Social.iconButton, height: Design.Social.iconButton)
            .contentShape(Circle())
            .glassEffect(.regular.interactive(), in: .circle)
    }
}

struct SocialIconButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { SocialIcon(icon: icon) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
    }
}

struct SocialFriendButton: View {
    let state: SocialFriends.State
    let action: () -> Void

    var body: some View {
        SocialIconButton(icon: FriendSymbol.icon(state), label: FriendSymbol.label(state), action: action)
    }
}

struct SocialProfileHeader<Info: View, Trailing: View>: View {
    let person: SocialPerson
    @ViewBuilder let info: () -> Info
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(spacing: Design.Space.l) {
            SocialAvatar(person: person, side: Design.Social.profileAvatar)
                .opensPicture(person)
            VStack(alignment: .leading, spacing: Design.Space.xs) {
                TileLabel(text: person.name, font: .title2.weight(.bold), color: .white)
                info()
            }
            trailing()
        }
    }
}

struct SocialFindButton: View {
    @State private var finding = false

    var body: some View {
        TopBarButton(systemName: "magnifyingglass", label: HomePage.TopButton.findFriends.label, look: .sliding) { finding = true }
            .sheet(isPresented: $finding) { SocialFindFriends() }
    }
}

extension SocialPerson {
    @MainActor static func myself(photo: String?) -> SocialPerson {
        var me = SocialSample.me
        me.avatarPath = CreateService.shared.isSignedIn ? photo : nil
        return me
    }
}

struct SocialMeButton: View {
    @ObservedObject private var account = CreateService.shared
    @ObservedObject private var photo = OwnAvatar.shared

    var body: some View {
        let me = SocialPerson.myself(photo: photo.path)
        SocialAvatar(person: me, side: TopBarSize.glass, fit: .topBar)
            .socialZoomAnchor(me, side: TopBarSize.glass)
            .topBarPictureGlass()
            .opensProfileWithZoom(me, page: .me)
            .task(id: account.socialUserID) { await photo.refresh() }
            .accessibilityLabel("Your profile")
    }
}

struct SocialFindFriends: View {
    @ObservedObject private var account = CreateService.shared
    @State private var query = ""
    @State private var found: [SocialFriends.Person] = []
    @State private var known: [SocialFriends.Person] = []
    @State private var rows: [SocialFriends.Friendship] = []
    @State private var busy: Set<String> = []
    @State private var problem: String?
    @State private var searching = false
    @Environment(\.socialPush) private var push
    private static let rowInsets = EdgeInsets(top: 0, leading: GlassField.inset * Design.Search.searchScopeInset,
                                              bottom: 0, trailing: GlassField.inset * Design.Search.searchScopeInset)

    private var me: String? { account.socialUserID }
    private var typed: Bool { SocialFriends.cleaned(query).count >= 2 }
    private var listed: Bool { typed ? !found.isEmpty : !known.isEmpty }

    private func people(_ state: SocialFriends.State) -> [SocialFriends.Person] {
        guard let me else { return [] }
        return known.filter { SocialFriends.state(of: $0.id, me: me, in: rows) == state }
    }

    var body: some View {
        NavigationStack {
            List {
                if let problem, listed {
                    Section {
                        Text(problem).font(.footnote).foregroundStyle(Palette.secondaryText)
                            .listRowBackground(Color.clear)
                            .listRowInsets(Self.rowInsets)
                    }
                }
                if typed {
                    section("People", found)
                } else {
                    section("Friend Requests", people(.incoming))
                    section("Friends", people(.friends))
                    section("Requested", people(.requested))
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .overlay { emptyState }
            .navigationTitle("Find Friends")
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search names")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { TapPhonesButton() }
            }
            .task(id: me) { await reload() }
            .task(id: query) { await search() }
            .refreshable { await reload() }
        }
        .tint(nil)
        .fittedSheetHeights()
        .preferredColorScheme(.dark)
        .pushesSocialPagesFromSheet()
    }

    @ViewBuilder private var emptyState: some View {
        if me == nil {
            ContentUnavailableView("Sign in to find friends", icon: "person.2",
                                   description: Text("Sign in on the Create tab first."))
        } else if let problem, !listed {
            ContentUnavailableView("Couldn't reach Social", icon: "wifi.exclamationmark",
                                   description: Text(problem))
        } else if typed, found.isEmpty, !searching {
            ContentUnavailableView.search(text: query)
        } else if !typed, known.isEmpty {
            ContentUnavailableView("No friends yet", icon: "person.2",
                                   description: Text("Search for someone's name to add them."))
        }
    }

    @ViewBuilder private func section(_ title: String, _ list: [SocialFriends.Person]) -> some View {
        if !list.isEmpty {
            Section {
                ForEach(list) { row($0) }
            } header: {
                Text(title).listRowInsets(Self.rowInsets)
            }
        }
    }

    private func row(_ person: SocialFriends.Person) -> some View {
        let shown = SocialPerson(name: person.name, color: ProfileColor.of(person.id).color, avatarPath: person.avatarPath)
        return HStack(spacing: Design.Space.l) {
            Button { push(.live(person)) } label: {
                HStack(spacing: Design.Space.l) {
                    SocialAvatar(person: shown, side: Design.Social.findFace)
                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                        TileLabel(text: person.name, font: .subheadline, color: .white)
                        if let handle = person.handle, person.displayName != nil {
                            TileLabel(text: "@\(handle)", font: .footnote, color: Palette.secondaryText)
                        }
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(person.name)
            action(for: person)
        }
        .padding(.vertical, Design.Space.ml)
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(Self.rowInsets)
    }

    @ViewBuilder private func action(for person: SocialFriends.Person) -> some View {
        if let me {
            let state = SocialFriends.state(of: person.id, me: me, in: rows)
            SocialFriendButton(state: state) {
                switch state {
                case .none: change(person) { try await account.requestFriend(person.id) }
                case .requested: change(person) { try await account.endFriendship(person.id) }
                case .incoming: change(person) { try await account.acceptFriend(person.id) }
                case .friends: push(.live(person))
                }
            }
            .disabled(busy.contains(person.id))
        }
    }

    private func change(_ person: SocialFriends.Person, _ work: @escaping () async throws -> Void) {
        busy.insert(person.id)
        Task {
            do {
                try await work()
                Haptics.success()
                if !known.contains(person) { known.append(person) }
                rows = try await account.friendships()
                problem = nil
            } catch where !error.isCancellation {
                problem = ErrorNotice.text(error)
            } catch {}
            busy.remove(person.id)
        }
    }

    private func reload() async {
        guard let me else { return }
        do {
            let fresh = try await account.friendships()
            let others = SocialFriends.others(me: me, in: fresh)
            known = try await account.people(ids: others)
            rows = fresh
            problem = nil
        } catch where !error.isCancellation {
            problem = ErrorNotice.text(error)
        } catch {}
    }

    private func search() async {
        guard me != nil, typed else { found = []; searching = false; return }
        searching = true
        defer { if !Task.isCancelled { searching = false } }
        do {
            let result = try await account.findPeople(query)
            guard !Task.isCancelled else { return }
            found = result
            problem = nil
        } catch where !error.isCancellation {
            problem = ErrorNotice.text(error)
        } catch {}
    }
}

enum SocialGhost: String, CaseIterable, Identifiable {
    case off, hour, day, twoDays, untilOff
    var id: String { rawValue }

    var title: String {
        switch self {
        case .off: "Off"
        case .hour: "1 hour"
        case .day: "24 hours"
        case .twoDays: "48 hours"
        case .untilOff: "Until turned off"
        }
    }

    var length: TimeInterval? {
        switch self {
        case .off, .untilOff: nil
        case .hour: 3600
        case .day: 86400
        case .twoDays: 172_800
        }
    }

    static func current(choice: String, until: String, now: Date = Date()) -> SocialGhost {
        guard let picked = SocialGhost(rawValue: choice) else { return .off }
        guard picked.length != nil else { return picked }
        guard let end = Double(until), now.timeIntervalSince1970 < end else { return .off }
        return picked
    }
}

@MainActor
enum SocialListening {
    private static var watch: AnyCancellable?
    private static var accountWatch: AnyCancellable?
    private static var playWatch: AnyCancellable?

    static func start() {
        guard watch == nil else { return }
        watch = MusicBackend.shared.player.$currentTrack
            .compactMap { $0 }
            .removeDuplicates { $0.id == $1.id }
            .sink { track in
                let title = track.title, artist = track.artistName
                Task { await share(title: title, artist: artist) }
            }
        playWatch = PlayHistoryStore.shared.recorded
            .sink { sharePlay($0) }
        accountWatch = CreateService.shared.$session
            .map { $0.flatMap { SocialFriends.userID(fromAccessToken: $0.accessToken) } }
            .removeDuplicates()
            .sink { me in
                SocialSettingsSync.accountChanged(to: me)
                if let me { SocialListening.signedIn(me) }
            }
    }

    static func signedIn(_ me: String) {
        guard let until = SocialFriends.ghostToSend(choice: FileDefaults.shared.string(forKey: "socialGhost") ?? "",
                                                    until: FileDefaults.shared.string(forKey: "socialGhostUntil") ?? "",
                                                    now: Date()) else { return }
        ghostChanges += 1
        let change = GhostChange(number: ghostChanges, account: me, until: until, hides: true)
        unsentGhost = change
        Task { await send(change) }
    }

    static var ghostOn: Bool {
        SocialGhost.current(choice: FileDefaults.shared.string(forKey: "socialGhost") ?? "",
                            until: FileDefaults.shared.string(forKey: "socialGhostUntil") ?? "") != .off
    }

    private static func share(title: String, artist: String) async {
        if let unsentGhost { await send(unsentGhost) }
        let account = CreateService.shared
        guard ListeningShare.sends(sharing: sharingOn, ghost: ghostOn, signedIn: account.socialUserID != nil,
                                   title: title, artist: artist) else { return }
        try? await account.shareListening(title: title, artist: artist)
    }

    static func sharePlay(_ entry: PlayHistoryEntry) {
        let account = CreateService.shared
        guard let row = PlayShare.row(sharing: sharingOn, ghost: ghostOn, signedIn: account.socialUserID != nil,
                                      title: entry.item.title, artist: entry.item.artistName,
                                      secondsListened: entry.secondsListened, counted: entry.counted,
                                      playedAt: entry.playedAt, calendar: .current) else { return }
        Task { try? await account.sharePlay(row) }
    }

    static var sharingOn: Bool {
        FileDefaults.shared.string(forKey: ListeningShare.key).map { $0 == "on" } ?? ListeningShare.onByDefault
    }

    static func sharingChanged(_ on: Bool) {
        let account = CreateService.shared
        guard account.socialUserID != nil else { return }
        if on, let track = MusicBackend.shared.player.currentTrack {
            let title = track.title, artist = track.artistName
            Task { await share(title: title, artist: artist) }
        } else if !on {
            Task { try? await account.clearListening() }
        }
    }

    private struct GhostChange {
        let number: Int
        let account: String
        let until: String?
        let hides: Bool
    }

    private static var ghostChanges = 0
    private static var unsentGhost: GhostChange?

    static func ghostChanged(_ picked: SocialGhost) {
        guard let me = CreateService.shared.socialUserID else { return }
        let until: String? = switch picked {
        case .off: nil
        case .untilOff: SocialFriends.ghostForever
        default: picked.length.map { SocialFriends.stamp(Date().addingTimeInterval($0)) }
        }
        ghostChanges += 1
        let change = GhostChange(number: ghostChanges, account: me, until: until, hides: picked != .off)
        unsentGhost = change
        Task { await send(change) }
    }

    private static func send(_ change: GhostChange) async {
        let account = CreateService.shared
        do {
            guard account.socialUserID == change.account else {
                sent(change)
                return
            }
            try await account.saveGhost(until: change.until)
            if change.hides { try await account.clearListening() }
            sent(change)
        } catch where !error.isCancellation {
            debugLog("Ghost mode was not sent, trying again at the next song: %@", SafeLog.error(error))
        } catch {}
    }

    private static func sent(_ change: GhostChange) {
        if unsentGhost?.number == change.number { unsentGhost = nil }
    }
}

struct SocialMyProfile: View {
    @ObservedObject private var photo = OwnAvatar.shared
    @ObservedObject private var account = CreateService.shared
    @FileStorage("socialGhost") private var ghostChoice = SocialGhost.off.rawValue
    @FileStorage("socialGhostUntil") private var ghostUntil = ""

    private var ghost: Binding<SocialGhost> {
        Binding(get: { SocialGhost.current(choice: ghostChoice, until: ghostUntil) }) { picked in
            ghostChoice = picked.rawValue
            ghostUntil = picked.length.map { String(Date().addingTimeInterval($0).timeIntervalSince1970) } ?? ""
            SocialListening.ghostChanged(picked)
        }
    }

    var body: some View {
        List {
            Section {
                SocialProfileHeader(person: .myself(photo: photo.path)) {
                    Text("\(SocialSample.myFriends) friends").font(.subheadline).foregroundStyle(Palette.secondaryText)
                } trailing: {
                    EmptyView()
                }
                .listRowBackground(Color.clear)
            }
            Section {
                Picker("Ghost mode", selection: ghost) {
                    ForEach(SocialGhost.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.menu)
                .tint(.white)
            } footer: {
                Text("Friends don't see your listens while ghost mode is on.")
            }
        }
        .listBoxGap()
        .scrollContentBackground(.hidden)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let me = account.socialUserID {
                ToolbarItem(placement: .topBarTrailing) {
                    SocialShareProfileButton(id: me, person: .myself(photo: photo.path))
                }
            }
        }
    }
}

struct SocialProfilePage: View {
    let profile: SocialProfile
    var fromChat = false
    @State private var requested = false
    @State private var pickingFriend = false
    @Environment(\.socialPush) private var push
    private static let favoriteSide = TileGrid.side(columns: 4)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SocialProfileHeader(person: profile.person) {
                    info
                } trailing: {
                    friendButton
                }
                .padding(.horizontal, TileGrid.inset)
                .padding(.top, Design.Space.l)
                if !profile.favorites.isEmpty {
                    LibrarySectionHeader(title: "Favorites")
                    HStack(alignment: .top, spacing: TileGrid.columnGap) {
                        ForEach(profile.favorites) { song in
                            Button { SocialPlay.play(song) } label: {
                                GridTile(title: song.title, subtitle: song.artist, side: Self.favoriteSide) {
                                    SocialCover(song: song, side: Self.favoriteSide)
                                }
                            }
                            .buttonStyle(.plain)
                            .songMenu { await SocialPlay.item(for: song) }
                        }
                    }
                    .padding(.horizontal, TileGrid.inset)
                }
                SocialGames(profile: profile)
            }
            .padding(.bottom, Design.Space.xxxl)
        }
        .task(id: profile.favorites.map(\.id)) { await SocialPlay.warm(profile.favorites) }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let id = profile.liveID {
                ToolbarItem(placement: .topBarTrailing) {
                    SocialShareProfileButton(id: id, person: profile.person)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                SocialProfileMenu(profile: profile)
            }
        }
        .picturesOpen()
    }

    @ViewBuilder private var info: some View {
        if profile.opensSchool {
            Button { push(.school) } label: {
                TileLabel(text: profile.knownFor, font: .subheadline, color: Palette.secondaryText)
            }
            .buttonStyle(.plain)
        } else if !profile.knownFor.isEmpty {
            TileLabel(text: profile.knownFor, font: .subheadline, color: Palette.secondaryText)
        }
        if !profile.shared.isEmpty {
            Button { pickingFriend = true } label: {
                HStack(spacing: Design.Space.s) {
                    SocialFaces(people: profile.shared, side: Design.Social.mutualFace)
                    TileLabel(text: sharedText, font: .footnote.weight(.semibold), color: .white)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mutual friends: \(sharedText)")
            .popover(isPresented: $pickingFriend) {
                PickListPopover(items: profile.shared, name: { $0.name }, caption: "Mutual friend",
                                picture: { SocialAvatar(person: $0, side: PickList.pictureSide) },
                                onPick: { person in
                                    pickingFriend = false
                                    push(.person(person))
                                })
                .presentationCompactAdaptation(.popover)
            }
        }
    }

    @ViewBuilder private var friendButton: some View {
        if let id = profile.liveID {
            SocialLiveFriendButton(id: id, person: profile.person, fromChat: fromChat)
        } else if profile.isFriend {
            SocialMessageButton(person: profile.person, fromChat: fromChat)
        } else {
            SocialFriendButton(state: requested ? SocialFriends.State.requested : .none) {
                Haptics.success()
                requested.toggle()
            }
        }
    }

    private var sharedText: String {
        let names = profile.shared.map(\.firstName).joined(separator: ", ")
        return profile.sharedMore > 0 ? "\(names) and \(profile.sharedMore) more friends" : names
    }
}

struct SocialLiveProfile: View {
    let person: SocialFriends.Person
    @State private var fresh: SocialFriends.Person?

    var body: some View {
        SocialProfilePage(profile: SocialProfile(live: fresh ?? person))
            .task { fresh = try? await CreateService.shared.socialProfile(person.id) }
    }
}

struct SocialMessageButton: View {
    let person: SocialPerson
    let fromChat: Bool
    @Environment(\.dismiss) private var dismiss
    @Environment(\.socialPush) private var push

    var body: some View {
        SocialIconButton(icon: "bubble", label: "Message") {
            if fromChat { dismiss() } else { push(.chat(person, fromProfile: true)) }
        }
    }
}

struct SocialLiveFriendButton: View {
    let id: String
    let person: SocialPerson
    var fromChat = false
    @ObservedObject private var account = CreateService.shared
    @State private var rows: [SocialFriends.Friendship] = []
    @State private var loaded = false
    @State private var busy = false

    private var state: SocialFriends.State {
        guard let me = account.socialUserID else { return .none }
        return SocialFriends.state(of: id, me: me, in: rows)
    }

    var body: some View {
        Group {
            if state == .friends {
                SocialMessageButton(person: person, fromChat: fromChat)
            } else {
                SocialFriendButton(state: state) { act() }
            }
        }
        .disabled(busy || !loaded)
        .task { await reload() }
    }

    private func act() {
        switch state {
        case .none: change { try await account.requestFriend(id) }
        case .requested: change { try await account.endFriendship(id) }
        case .incoming: change { try await account.acceptFriend(id) }
        case .friends: break
        }
    }

    private func reload() async {
        if let fresh = try? await account.friendships() { rows = fresh }
        loaded = true
    }

    private func change(_ work: @escaping () async throws -> Void) {
        busy = true
        Task {
            if (try? await work()) != nil { Haptics.success() }
            await reload()
            busy = false
        }
    }
}

struct SocialFaces: View {
    let people: [SocialPerson]
    let side: CGFloat

    var body: some View {
        HStack(spacing: -side * Design.Social.facesOverlap) {
            ForEach(Array(people.enumerated()), id: \.element.id) { index, person in
                SocialAvatar(person: person, side: side)
                    .mask {
                        ZStack {
                            Rectangle()
                            if index < people.count - 1 {
                                RoundedRectangle(cornerRadius: Picture.ring(around: side, padding: Design.Social.facesRing, .person), style: .continuous)
                                    .frame(width: side + Design.Social.facesRing * 2, height: side + Design.Social.facesRing * 2)
                                    .offset(x: side * (1 - Design.Social.facesOverlap))
                                    .blendMode(.destinationOut)
                            }
                        }
                        .compositingGroup()
                    }
            }
        }
    }
}

struct SocialSchoolPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                LibrarySectionHeader(title: "Top Songs") { SocialPageHost(page: .top50) }
                ForEach(Array(SocialSample.top50.prefix(SocialSchoolList.shown).enumerated()), id: \.element.id) { index, row in
                    SocialChartRow(rank: index + 1, row: row, showsMove: false, extraOnly: true)
                }
                LibrarySectionHeader(title: "Top Artists") { SocialPageHost(page: .topArtists) }
                ForEach(Array(SocialSample.artists.prefix(SocialSchoolList.shown).enumerated()), id: \.element.id) { index, artist in
                    SocialSchoolArtistRow(rank: index + 1, artist: artist)
                }
            }
            .padding(.bottom, Design.Space.xxxl)
        }
        .socialPageTitle(SocialSchoolName.shown, subtitle: "\(SocialSample.schoolSize) students · Week of \(SocialSample.week)")
    }
}

struct SocialPageTitle: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 0) {
            TileLabel(text: title, font: .headline, color: .white, alignment: .center)
            TileLabel(text: subtitle, font: .caption, color: Palette.secondaryText, alignment: .center)
        }
    }
}

extension View {
    func socialPageTitle(_ title: String, subtitle: String) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { SocialPageTitle(title: title, subtitle: subtitle) }
            }
    }
}

enum SocialSchoolName {
    static var shown: String {
        let picked = FileDefaults.shared.string(forKey: "socialSchool") ?? ""
        return picked.isEmpty ? SocialSample.school : picked
    }
}

enum SocialSchoolList {
    static let shown = 3
}

struct SocialRank: View {
    let rank: Int

    var body: some View {
        Text("\(rank)")
            .font(.system(size: Design.Album.dividerNumberFontSize))
            .foregroundStyle(.white)
    }
}

struct SocialChartRow: View {
    let rank: Int
    let row: SocialChartSong
    let showsMove: Bool
    var extraOnly = false

    var body: some View {
        Button { SocialPlay.play(row.song) } label: {
            HStack(spacing: Design.Space.l) {
                VStack(spacing: Design.Space.xxs) {
                    SocialRank(rank: rank)
                    if showsMove { move }
                }
                .frame(width: Design.Social.rankWidth)
                SocialCover(song: row.song, side: Design.Social.chartArt)
                VStack(alignment: .leading, spacing: Design.Space.xxs) {
                    TileLabel(text: row.song.title, font: .body, color: .white)
                    TileLabel(text: row.song.artist, font: .subheadline, color: Palette.secondaryText)
                }
                HStack(spacing: Design.Social.facesCountGap) {
                    SocialFaces(people: row.listeners, side: Design.Social.chartFace)
                    Text(extraOnly ? "+\(row.plays - row.listeners.count)" : "\(row.plays)")
                        .font(.subheadline)
                        .foregroundStyle(Palette.secondaryText)
                }
            }
            .padding(.horizontal, TileGrid.inset)
            .padding(.vertical, Design.Space.s)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private var move: some View {
        switch row.move {
        case nil: Text("New").font(.caption2).foregroundStyle(.red)
        case 0?: Text("–").font(.caption2).foregroundStyle(Palette.secondaryText)
        case let step? where step > 0: Label("\(step)", icon: "arrowtriangle.up.fill").labelStyle(SocialMoveLabel()).foregroundStyle(Palette.success)
        case let step?: Label("\(-step)", icon: "arrowtriangle.down.fill").labelStyle(SocialMoveLabel()).foregroundStyle(.red)
        }
    }
}

struct SocialMoveLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Design.Space.xxs) {
            configuration.icon.font(.system(.caption2).weight(.bold)).imageScale(.small)
            configuration.title.font(.caption2)
        }
    }
}

struct SocialSchoolArtistRow: View {
    let rank: Int
    let artist: SocialSchoolArtist
    @State private var requested = false
    @Environment(\.socialPush) private var push

    var body: some View {
        if let top = artist.listeners.first {
            HStack(spacing: Design.Space.l) {
                Button { push(.listeners(artist.name)) } label: {
                    HStack(spacing: Design.Space.l) {
                        SocialRank(rank: rank)
                            .frame(width: Design.Social.rankWidth)
                        ArtistPhotoView(name: artist.name, size: Design.Social.chartArt)
                        VStack(alignment: .leading, spacing: Design.Space.xxs) {
                            TileLabel(text: artist.name, font: .body, color: .white)
                            HStack(spacing: Design.Space.xs) {
                                Text("#1").font(.subheadline).foregroundStyle(Palette.secondaryText)
                                SocialAvatar(person: top.person, side: Design.Social.topListenerFace)
                                TileLabel(text: "\(top.person.name) · \(top.plays) plays", font: .subheadline, color: Palette.secondaryText)
                            }
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if SocialSample.friends.contains(top.person) {
                    SocialIconButton(icon: FriendSymbol.icon(.friends), label: FriendSymbol.label(.friends)) {
                        push(.person(top.person))
                    }
                } else {
                    SocialFriendButton(state: requested ? SocialFriends.State.requested : .none) {
                        Haptics.success()
                        requested.toggle()
                    }
                }
            }
            .padding(.horizontal, TileGrid.inset)
            .padding(.vertical, Design.Space.s)
        }
    }
}

struct SocialTop50Page: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(Array(SocialSample.top50.enumerated()), id: \.element.id) { index, row in
                    SocialChartRow(rank: index + 1, row: row, showsMove: true)
                }
            }
            .padding(.top, Design.Space.s)
            .padding(.bottom, Design.Space.xxxl)
        }
        .socialPageTitle("\(SocialSchoolName.shown.components(separatedBy: " ").first ?? SocialSchoolName.shown) Top 50",
                         subtitle: "Week of \(SocialSample.week) · updates Sunday")
    }
}

struct SocialTopArtistsPage: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(Array(SocialSample.artists.enumerated()), id: \.element.id) { index, artist in
                    SocialSchoolArtistRow(rank: index + 1, artist: artist)
                }
            }
            .padding(.top, Design.Space.s)
            .padding(.bottom, Design.Space.xxxl)
        }
        .socialPageTitle("Top Artists", subtitle: "Week of \(SocialSample.week)")
    }
}

struct SocialListenersPage: View {
    let artist: SocialSchoolArtist

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Design.Social.sectionGap) {
                VStack(spacing: Design.Space.m) {
                    ArtistPhotoView(name: artist.name, size: 104)
                    Text("\(SocialSchoolName.shown) listeners this week").font(.subheadline).foregroundStyle(Palette.secondaryText)
                }
                .frame(maxWidth: .infinity)
                ForEach(Array(artist.listeners.enumerated()), id: \.element.id) { index, listener in
                    row(index, listener)
                }
            }
            .padding(.horizontal, TileGrid.inset)
            .padding(.bottom, Design.Space.xxxl)
        }
        .navigationTitle(artist.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ index: Int, _ listener: SocialListener) -> some View {
        HStack(alignment: .top, spacing: Design.Space.l) {
            Text("#\(index + 1)")
                .font(.footnote.weight(.heavy))
                .foregroundStyle(index < 3 ? .black : .white)
                .padding(.horizontal, Design.Space.m)
                .padding(.vertical, Design.Social.listenersRankVertical)
                .background(Capsule().fill(index < 3 ? SocialMedal.colors[index] : Palette.controlBackground))
                .padding(.top, Design.Space.l)
            SocialAvatar(person: listener.person, side: 52)
                .opensProfile(listener.person)
            VStack(alignment: .leading, spacing: Design.Space.s) {
                HStack(alignment: .firstTextBaseline) {
                    Text(listener.person.name).font(.title3.weight(.bold)).foregroundStyle(.white)
                        .opensProfile(listener.person, zoomsFromHere: false)
                    Spacer(minLength: 8)
                    Text("\(listener.plays) plays").font(.subheadline).foregroundStyle(Palette.secondaryText)
                }
                Text("\(listener.time) listened").font(.subheadline).foregroundStyle(Palette.secondaryText)
                SocialChips(songs: listener.songs)
            }
        }
    }
}

struct SocialChips: View {
    let songs: [SocialSong]

    var body: some View {
        SocialFlow(spacing: Design.Space.s) {
            ForEach(songs) { song in
                Button { SocialPlay.play(song) } label: {
                    PictureCard(look: .chips, trailing: Design.Space.ml) {
                        SocialCover(song: song, side: PictureCardLook.chips.side, fit: .card)
                    } content: {
                        Text(song.title).font(PictureCardLook.chips.title).foregroundStyle(.white).lineLimit(1)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct SocialFlow: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        let frames = place(subviews, width: width)
        let bottom = frames.map(\.maxY).max() ?? 0
        let right = frames.map(\.maxX).max() ?? 0
        return CGSize(width: proposal.width ?? right, height: bottom)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (frame, view) in zip(place(subviews, width: bounds.width), subviews) {
            view.place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: ProposedViewSize(frame.size))
        }
    }

    private func place(_ subviews: Subviews, width: CGFloat) -> [CGRect] {
        var x: CGFloat = 0
        var y: CGFloat = 0
        var line: CGFloat = 0
        return subviews.map { view in
            let size = view.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if x > 0, x + size.width > width {
                x = 0
                y += line + spacing
                line = 0
            }
            defer {
                x += size.width + spacing
                line = max(line, size.height)
            }
            return CGRect(origin: CGPoint(x: x, y: y), size: CGSize(width: min(size.width, width), height: size.height))
        }
    }
}
#endif
