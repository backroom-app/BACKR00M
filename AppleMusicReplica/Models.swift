import Foundation

struct Song: Identifiable, Hashable {
    let id = UUID()
    let number: Int
    let title: String
    let durationSeconds: Int
}

struct Album: Identifiable {
    let id = UUID()
    let title: String
    let artists: String
    let metadata: String
    let songs: [Song]

    var footerText: String {
        let count = songs.count
        let totalMinutes = songs.reduce(0) { $0 + $1.durationSeconds } / 60
        let songLabel = count == 1 ? "song" : "songs"
        return "\(count) \(songLabel), \(totalMinutes) minutes"
    }
}

extension Album {
    static let sample = Album(
        title: "16*29",
        artists: "Playboi Carti, Lil Uzi Vert, Gunna",
        metadata: "Hip-Hop/Rap • 2023",
        songs: [
            Song(number: 1, title: "Might (feat. Gunna)", durationSeconds: 360),
            Song(number: 2, title: "Stop Breathing", durationSeconds: 215),
            Song(number: 3, title: "Neon Lights", durationSeconds: 198),
            Song(number: 4, title: "Hollywood Heart", durationSeconds: 184),
            Song(number: 5, title: "Pain 1993 (feat. All Stars)", durationSeconds: 221),
            Song(number: 6, title: "No Hook", durationSeconds: 187),
            Song(number: 7, title: "Demon Time", durationSeconds: 176)
        ]
    )
}