#if DEBUG
import MapKit
import SwiftUI

@MainActor
final class SchoolFinder: NSObject, ObservableObject, MKLocalSearchCompleterDelegate {
    @Published private(set) var rows: [SchoolPlace] = []
    @Published private(set) var failed = false
    @Published private(set) var asked = ""
    private let completer = MKLocalSearchCompleter()

    override init() {
        super.init()
        completer.delegate = self
        completer.resultTypes = .pointOfInterest
        completer.pointOfInterestFilter = MKPointOfInterestFilter(including: [.school])
        completer.region = MKCoordinateRegion(.world)
    }

    func search(_ text: String) {
        failed = false
        guard let query = SchoolSearch.query(text) else {
            asked = ""
            rows = []
            completer.cancel()
            return
        }
        asked = query
        completer.queryFragment = query
    }

    nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        MainActor.assumeIsolated {
            let found = self.completer.results.map { SchoolPlace(name: $0.title, place: $0.subtitle) }
            rows = SchoolSearch.rows(found, for: asked)
        }
    }

    nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        let cancelled = error.isCancellation
        MainActor.assumeIsolated {
            guard !cancelled else { return }
            failed = true
            rows = []
        }
    }
}

struct SocialSchoolSearchPage: View {
    @Binding var school: String
    @StateObject private var finder = SchoolFinder()
    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            if finder.asked.isEmpty {
                Section {
                    if !school.isEmpty {
                        pick(school, place: "", chosen: true)
                    }
                    Button { choose("") } label: {
                        HStack {
                            Text("No School").foregroundStyle(.white)
                            Spacer(minLength: Design.Space.s)
                            if school.isEmpty { Image(icon: "checkmark").foregroundStyle(.white) }
                        }
                    }
                    .buttonStyle(.plain)
                } footer: {
                    Text("Search for your school by name. Schools are found with Apple Maps; only what you type is sent.")
                }
            } else {
                ForEach(finder.rows, id: \.self) { found in
                    pick(found.name, place: found.place, chosen: found.name == school)
                }
            }
        }
        .listBoxGap()
        .overlay { emptyState }
        .navigationTitle("School")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search schools")
        .onChange(of: query, initial: true) { finder.search(query) }
    }

    @ViewBuilder private var emptyState: some View {
        if finder.failed {
            ContentUnavailableView("Couldn't search schools", icon: "wifi.exclamationmark",
                                   description: Text("Check your connection and try again."))
        } else if !finder.asked.isEmpty && finder.rows.isEmpty {
            ContentUnavailableView.search(text: query)
        }
    }

    private func pick(_ name: String, place: String, chosen: Bool) -> some View {
        Button { choose(name) } label: {
            HStack(spacing: Design.Space.l) {
                VStack(alignment: .leading, spacing: Design.Space.xxs) {
                    TileLabel(text: name, font: .body, color: .white)
                    if !place.isEmpty {
                        TileLabel(text: place, font: .subheadline, color: Palette.secondaryText)
                    }
                }
                Spacer(minLength: Design.Space.s)
                if chosen { Image(icon: "checkmark").foregroundStyle(.white) }
            }
        }
        .buttonStyle(.plain)
    }

    private func choose(_ name: String) {
        school = name
        dismiss()
    }
}
#endif
