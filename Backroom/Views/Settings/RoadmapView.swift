import SwiftUI

struct RoadmapView: View {
    private let shipped: [(String, String)] = [
        ("One take per song", "Song groups keep the newest take + keepers, never hundreds of dupes."),
        ("16*29 collab pool", "Uzi + Carti eras merge into one album; discs split by year."),
        ("Correct artists + years", "No more (prod. ...) artists; years come from the real dates, never 2026."),
        ("Instant launch", "Albums + the mini player show on open, no delay."),
        ("Missing-song fallback", "Deleted audio shows placeholder art + Now Playing, everywhere."),
        ("Archive + artwork managers", "Restore/delete and cover picks live in their own screens."),
        ("2 / 3 / 4 column grid", "Library grid density actually switches."),
    ]
    private let next: [(String, String)] = [
        ("Finish era staging", "Yandhi, Vultures, WLR, Pink Tape, Eternal Atake, Barter 16, LUV vs TW2."),
        ("More collab pools", "Any multi-tracker era merges the same way 16*29 does."),
        ("Lyrics", "Time-synced lyrics where the providers have them."),
        ("Smarter downloads", "Skip snippets, prefer keepers — automatically."),
    ]

    var body: some View {
        List {
            Section("Shipped") {
                ForEach(shipped, id: \.0) { item in
                    entry(item)
                }
            }
            Section("Up Next") {
                ForEach(next, id: \.0) { item in
                    entry(item)
                }
            }
        }
        .listBoxGap()
        .navigationTitle("Changelog")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
    }

    private func entry(_ item: (String, String)) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.xxs) {
            Text(item.0)
            Text(item.1)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
