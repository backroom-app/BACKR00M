import SwiftUI

struct LibraryView: View {
    var body: some View {
        NavigationStack {
            AlbumDetailView(album: .sample)
        }
    }
}

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Home", systemImage: "house")
                .navigationTitle("Home")
        }
    }
}

struct RadioView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Radio", systemImage: "dot.radiowaves.left.and.right")
                .navigationTitle("Radio")
        }
    }
}

struct SearchView: View {
    @State private var query = ""

    var body: some View {
        NavigationStack {
            ContentUnavailableView("Search", systemImage: "magnifyingglass")
                .navigationTitle("Search")
        }
        .searchable(text: $query, placement: .automatic, prompt: "Search")
    }
}