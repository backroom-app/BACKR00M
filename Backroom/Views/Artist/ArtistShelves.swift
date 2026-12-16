import SwiftUI

@MainActor
final class ArtistSectionStore: ObservableObject {
    static let shared = ArtistSectionStore()
    @Published private(set) var order: [ArtistShelf]

    private init() {
        order = ArtistSectionOrder.arranged(saved: FileDefaults.shared.stringArray(forKey: ArtistSectionOrder.key) ?? [])
    }

    func move(from source: IndexSet, to destination: Int) {
        order = ArtistSectionOrder.moving(order, from: source, to: destination)
        FileDefaults.shared.set(ArtistSectionOrder.saved(order), forKey: ArtistSectionOrder.key)
    }
}

struct ArtistSectionsSheet: View {
    @ObservedObject private var store = ArtistSectionStore.shared

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.order, id: \.self) { shelf in
                    Text(shelf.title)
                }
                .onMove { store.move(from: $0, to: $1) }
            }
            .listBoxGap()
            .environment(\.editMode, .constant(.active))
            .navigationTitle("Edit Sections")
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(nil)
        .fittedSheetHeights()
        .preferredColorScheme(.dark)
    }
}

extension OnlineArtist {
    static func library(_ name: String) -> OnlineArtist {
        OnlineArtist(provider: .itunes, artistID: "", name: name, artworkURL: nil, subtitle: "Artist")
    }

    var isLibraryOnly: Bool { artistID.isEmpty }
}

struct ArtistPageView: View {
    let name: String
    @State private var artist: OnlineArtist?
    @State private var looked: Bool

    init(name: String) {
        self.name = name
        let known = ArtistPageLink.cached(name)
        _artist = State(initialValue: known)
        _looked = State(initialValue: known != nil || ArtistPageLink.knownMissing(name))
    }

    var body: some View {
        Group {
            if let artist {
                OnlineArtistView(artist: artist)
            } else if looked {
                OnlineArtistView(artist: .library(name))
            } else {
                Color.black.ignoresSafeArea()
                    .overlay { LoadingRingView() }
            }
        }
        .task(id: name) {
            guard !looked else { return }
            artist = await ArtistPageLink.find(name)
            looked = true
        }
    }
}
