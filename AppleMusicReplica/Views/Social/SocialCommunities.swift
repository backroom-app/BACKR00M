#if DEBUG
import SwiftUI

struct SocialRoom: Identifiable {
    let name: String
    let members: String
    let listening: Int
    let covers: [[Color]]
    let isArtist: Bool
    var id: String { name }
}

struct JoinRequest: Identifiable {
    let person: SocialPerson
    let knownBy: Int
    var id: String { person.id }
    var trusted: Bool { knownBy >= 3 }
}

extension SocialSample {
    static let rooms: [SocialRoom] = [
        SocialRoom(name: "Late Night Drives", members: "12.4k members · by BACKD00R", listening: 38,
                   covers: [ladder.colors, neonExit.colors, floridaStatic.colors], isArtist: false),
        SocialRoom(name: "Lumen", members: "Artist room · 8.1k members", listening: 21, covers: [neonExit.colors], isArtist: true),
        SocialRoom(name: "Nightline", members: "Artist room · 3.2k members", listening: 9, covers: [ladder.colors], isArtist: true),
        SocialRoom(name: "Deluxe Hunters", members: "1.9k members · by BACKD00R", listening: 6,
                   covers: [goldenHour.colors, floridaStatic.colors, neonExit.colors], isArtist: false),
    ]
    static let inRoom: [(person: SocialPerson, song: String, trusted: Bool)] = [
        (maya, "Neon Exit", true), (jordan, "Florida Static", true),
        (sam, "Ladder to the Sky", true), (lena, "Golden Hour Drive", false),
    ]
    static let requests: [JoinRequest] = [
        JoinRequest(person: SocialPerson(name: "Ava", handle: "@ava", colors: [.pink, .orange]), knownBy: 5),
        JoinRequest(person: SocialPerson(name: "Theo", handle: "@theo", colors: [.blue, .teal]), knownBy: 0),
    ]
}

struct SocialCommunities: View {
    @State private var joined: Set<String> = ["Late Night Drives"]
    @State private var letIn: Set<String> = []

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            SocialDayHeader(title: "In the room: Late Night Drives")
            HStack(alignment: .top, spacing: 8) {
                ForEach(SocialSample.inRoom, id: \.person.id) { member in
                    VStack(spacing: 4) {
                        SocialAvatar(person: member.person, size: 52)
                            .overlay(alignment: .bottomTrailing) {
                                if member.trusted { TrustBadge() }
                            }
                        Text(member.song).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
            HStack(alignment: .top, spacing: 10) {
                SocialAvatar(person: SocialSample.sam, size: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sam").font(.subheadline.weight(.semibold))
                    Text("Best song for a 2am highway? Mine is Ladder to the Sky.").font(.subheadline)
                    Text("24 replies · 1 h").font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(Palette.controlBackground, in: RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal)
            SocialDayHeader(title: "Join requests")
            ForEach(SocialSample.requests) { request in
                SocialPersonRow(person: request.person, headline: request.person.name,
                                detail: request.trusted ? "Added by \(request.knownBy) members · let in automatically"
                                                        : "No members know them · waits for a room mod") {
                    if request.trusted {
                        TrustBadge(label: "Trusted")
                    } else if letIn.contains(request.id) {
                        Button("Let In") { letIn.remove(request.id) }.buttonStyle(.glassPillCompact)
                    } else {
                        Button("Review") { letIn.insert(request.id) }.buttonStyle(.universalCompact)
                    }
                }
            }
            SocialDayHeader(title: "Rooms")
            ForEach(SocialSample.rooms) { room in
                roomRow(room)
            }
            Text("Every artist has a room. Ask to start a new one.")
                .font(.footnote).foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
    }

    private func roomRow(_ room: SocialRoom) -> some View {
        HStack(spacing: 12) {
            if room.isArtist, let colors = room.covers.first {
                Circle().fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 64, height: 64)
            } else {
                RoomMosaic(covers: room.covers)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(room.name).font(.body.weight(.semibold)).lineLimit(1)
                Text(room.members).font(.footnote).foregroundStyle(.secondary).lineLimit(1)
                Label("\(room.listening) listening now", systemImage: "waveform")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            if joined.contains(room.id) {
                Button("Joined") { joined.remove(room.id) }.buttonStyle(.glassPillCompact)
            } else {
                Button("Join") { joined.insert(room.id) }.buttonStyle(.universalCompact)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
    }
}

struct RoomMosaic: View {
    let covers: [[Color]]

    var body: some View {
        HStack(spacing: 0) {
            gradient(0)
            VStack(spacing: 0) {
                gradient(1)
                gradient(2)
            }
        }
        .frame(width: 64, height: 64)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func gradient(_ index: Int) -> some View {
        Rectangle().fill(LinearGradient(colors: covers[index % covers.count], startPoint: .topLeading, endPoint: .bottomTrailing))
    }
}

struct TrustBadge: View {
    var label: String?

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "checkmark.shield.fill")
            if let label { Text(label) }
        }
        .font(.caption2.weight(.semibold))
        .padding(.horizontal, label == nil ? 4 : 7)
        .padding(.vertical, 3)
        .background(Color(.systemGray5), in: Capsule())
        .accessibilityLabel("Trusted")
    }
}
#endif
