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

struct SocialSettingsSections: View {
    @FileStorage("socialSchoolRankings") private var rankings = "on"
    @FileStorage("socialSchool") private var school = SocialSample.school
    @FileStorage("socialFriendRequests") private var requests = SocialFriendRequests.needOK.rawValue
    @FileStorage("socialMessagesFrom") private var messages = SocialMessagesFrom.friends.rawValue
    @FileStorage("socialProfileSong") private var profileSong = SocialSample.espresso.id
    @FileStorage("socialFavoriteFour") private var favorites = SocialSample.defaultFavorites.map(\.id).joined(separator: "\n")

    var body: some View {
        Section {
            Toggle("Show me in school rankings", isOn: Binding(get: { rankings == "on" }) { rankings = $0 ? "on" : "off" })
            Picker("School", selection: $school) {
                ForEach(SocialSample.schools, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.navigationLink)
        } footer: {
            Text("When off, your plays still count toward the charts, but your name never shows as anyone's #1 listener.")
        }
        Section {
            Picker("Friend requests", selection: $requests) {
                ForEach(SocialFriendRequests.allCases) { Text($0.title).tag($0.rawValue) }
            }
            .pickerStyle(.navigationLink)
            Picker("Messages from", selection: $messages) {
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
                        HStack(spacing: 12) {
                            SocialCover(song: song, side: 44)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(song.title).foregroundStyle(.white)
                                Text(song.artist).font(.subheadline).foregroundStyle(Palette.secondaryText)
                            }
                            Spacer(minLength: 8)
                            if picked.contains(song.id) { Image(systemName: "checkmark").foregroundStyle(.white) }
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
