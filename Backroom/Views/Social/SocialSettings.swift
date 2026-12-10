#if DEBUG
import SwiftUI

enum SocialFriendRequests: String, CaseIterable, Identifiable {
    case needOK, off
    var id: String { rawValue }
    var title: String { self == .needOK ? "Need your OK" : "Off" }
}

enum SocialMessagesFrom: String, CaseIterable, Identifiable {
    case friends, nobody
    var id: String { rawValue }
    var title: String { self == .friends ? "Friends only" : "Nobody" }
}

@MainActor
enum SocialSettingsSync {
    static let rankingsKey = "socialSchoolRankings"
    static let requestsKey = "socialFriendRequests"
    static let messagesKey = "socialMessagesFrom"
    static let sentForKey = "socialSettingsSentFor"

    static func settings(requests: String, messages: String, rankings: String) -> SocialFriends.Settings {
        SocialFriends.Settings(friendRequests: requests != SocialFriendRequests.off.rawValue,
                               messagesFromNobody: messages == SocialMessagesFrom.nobody.rawValue,
                               schoolRankings: rankings != "off")
    }

    static var local: SocialFriends.Settings {
        let saved = FileDefaults.shared
        return settings(requests: saved.string(forKey: requestsKey) ?? SocialFriendRequests.needOK.rawValue,
                        messages: saved.string(forKey: messagesKey) ?? SocialMessagesFrom.friends.rawValue,
                        rankings: saved.string(forKey: rankingsKey) ?? "on")
    }

    static func needsSending(for me: String) -> Bool {
        FileDefaults.shared.string(forKey: sentForKey) != me
    }

    static func accountChanged(to me: String?) {
        guard let me else {
            FileDefaults.shared.removeObject(forKey: sentForKey)
            return
        }
        guard needsSending(for: me) else { return }
        Task { await send(local, for: me) }
    }

    @discardableResult
    static func send(_ wanted: SocialFriends.Settings, for me: String) async -> Bool {
        let account = CreateService.shared
        do {
            try await account.saveSocialSettings(wanted)
            if account.socialUserID == me { FileDefaults.shared.set(me, forKey: sentForKey) }
            return true
        } catch where !error.isCancellation {
            NSLog("Social settings were not saved: %@", error.localizedDescription)
        } catch {}
        return false
    }
}

struct SocialSettingsSections: View {
    @ObservedObject private var account = CreateService.shared
    @FileStorage(SocialSettingsSync.rankingsKey) private var rankings = "on"
    @FileStorage("socialSchool") private var school = SocialSample.school
    @FileStorage(SocialSettingsSync.requestsKey) private var requests = SocialFriendRequests.needOK.rawValue
    @FileStorage(SocialSettingsSync.messagesKey) private var messages = SocialMessagesFrom.friends.rawValue
    @FileStorage("socialProfileSong") private var profileSong = SocialSample.espresso.id
    @FileStorage("socialFavoriteFour") private var favorites = SocialSample.defaultFavorites.map(\.id).joined(separator: "\n")

    private var settings: SocialFriends.Settings {
        SocialSettingsSync.settings(requests: requests, messages: messages, rankings: rankings)
    }

    var body: some View {
        Group {
            Section {
                Toggle("Show me in school rankings", isOn: Binding(get: { rankings == "on" }) { on in
                    let before = rankings
                    rankings = on ? "on" : "off"
                    saveSettings { rankings = before }
                })
                Picker("School", selection: $school) {
                    ForEach(SocialSample.schools, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.navigationLink)
            } footer: {
                Text("When off, your plays still count toward the charts, but your name never shows as anyone's #1 listener.")
            }
            Section {
                Picker("Friend requests", selection: Binding(get: { requests }) { picked in
                    let before = requests
                    requests = picked
                    saveSettings { requests = before }
                }) {
                    ForEach(SocialFriendRequests.allCases) { Text($0.title).tag($0.rawValue) }
                }
                .pickerStyle(.navigationLink)
                Picker("Messages from", selection: Binding(get: { messages }) { picked in
                    let before = messages
                    messages = picked
                    saveSettings { messages = before }
                }) {
                    ForEach(SocialMessagesFrom.allCases) { Text($0.title).tag($0.rawValue) }
                }
                .pickerStyle(.navigationLink)
                Picker("Profile song", selection: Binding(get: { profileSong }) { profileSong = $0; saveProfile(song: $0, favorites: favorites) }) {
                    ForEach(SocialSample.pickable) { Text($0.title).tag($0.id) }
                }
                .pickerStyle(.navigationLink)
                NavigationLink { SocialFavoriteFourPage(saved: Binding(get: { favorites }) { favorites = $0; saveProfile(song: profileSong, favorites: $0) }) } label: {
                    LabeledContent("Favorite four", value: "Edit")
                }
            }
        }
        .task(id: account.socialUserID) { await loadSettings() }
    }

    private func show(_ saved: SocialFriends.Settings) {
        rankings = saved.schoolRankings ? "on" : "off"
        requests = saved.friendRequests ? SocialFriendRequests.needOK.rawValue : SocialFriendRequests.off.rawValue
        messages = saved.messagesFromNobody ? SocialMessagesFrom.nobody.rawValue : SocialMessagesFrom.friends.rawValue
    }

    private func loadSettings() async {
        guard let me = account.socialUserID else { return }
        if SocialSettingsSync.needsSending(for: me) {
            await SocialSettingsSync.send(settings, for: me)
            return
        }
        do {
            let saved = try await account.socialSettings()
            guard !Task.isCancelled, account.socialUserID == me else { return }
            if let saved { show(saved) } else { await SocialSettingsSync.send(settings, for: me) }
        } catch where !error.isCancellation {
            NSLog("Social settings were not read: %@", error.localizedDescription)
        } catch {}
    }

    private func saveSettings(undo: @escaping () -> Void) {
        guard let me = account.socialUserID else { return }
        let wanted = settings
        Task {
            guard await !SocialSettingsSync.send(wanted, for: me), settings == wanted else { return }
            undo()
        }
    }

    private func saveProfile(song: String, favorites: String) {
        let account = CreateService.shared
        guard account.socialUserID != nil else { return }
        let songs = SocialSample.pickable
        let profile = songs.first { $0.id == song }?.backend
        let picked = favorites.split(separator: "\n").compactMap { id in songs.first { $0.id == String(id) }?.backend }
        Task { try? await account.saveSocialProfile(song: profile, favorites: picked) }
    }
}

struct SocialFavoriteFourPage: View {
    @Binding var saved: String

    private var picked: [String] { saved.split(separator: "\n").map(String.init) }

    var body: some View {
        Form {
            Section {
                ForEach(SocialSample.pickable) { song in
                    Button { toggle(song) } label: {
                        HStack(spacing: Design.Space.l) {
                            SocialCover(song: song, side: 44)
                            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                                Text(song.title).foregroundStyle(.white)
                                Text(song.artist).font(.subheadline).foregroundStyle(Palette.secondaryText)
                            }
                            Spacer(minLength: 8)
                            if picked.contains(song.id) { Image(icon: "checkmark").foregroundStyle(.white) }
                        }
                    }
                    .buttonStyle(.plain)
                }
            } footer: {
                Text("Pick up to four. They show on your profile.")
            }
        }
        .listBoxGap()
        .navigationTitle("Favorite four")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggle(_ song: SocialSong) {
        var list = picked
        if let index = list.firstIndex(of: song.id) {
            list.remove(at: index)
        } else if list.count < 4 {
            list.append(song.id)
        } else {
            return
        }
        saved = list.joined(separator: "\n")
    }
}
#endif
