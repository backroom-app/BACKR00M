import SwiftUI

enum DuplicateText {
    static func size(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }

    static func length(_ seconds: TimeInterval?) -> String? {
        guard let seconds, seconds > 0 else { return nil }
        let total = Int(seconds.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    @MainActor
    static func detail(_ id: String, in library: DuplicateLibrary) -> String {
        let info = library.info[id]
        return [info?.quality, length(library.tracks[id]?.duration), info.map { size($0.bytes) }]
            .compactMap { $0 }
            .joined(separator: " · ")
    }

    static func songs(_ count: Int) -> String {
        count == 1 ? "1 song is" : "\(count) songs are"
    }

    static func copies(_ count: Int) -> String {
        count == 1 ? "1 copy" : "\(count) copies"
    }
}

struct DuplicateCopyRow: View {
    @ObservedObject private var library = DuplicateLibrary.shared
    let id: String
    var title: String?
    var isBest = false
    var picked: Bool?

    var body: some View {
        let item = library.tracks[id]
        HStack(spacing: 12) {
            ArtworkView(url: item?.artworkURL, size: 44, cornerRadius: 6)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(title ?? item?.albumTitle ?? "")
                        .font(.body.weight(.medium))
                        .lineLimit(1)
                    if isBest {
                        Text("Best")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                }
                Text(DuplicateText.detail(id, in: library))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            if let picked {
                SelectionMark(isOn: picked)
            }
        }
        .contentShape(Rectangle())
    }
}

struct DuplicatesView: View {
    @ObservedObject private var library = DuplicateLibrary.shared
    @State private var reviewing = false

    var body: some View {
        List {
            if library.isChecking || library.looking {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(library.toCheck > 0 ? "Checking \(library.checked) of \(library.toCheck) songs" : "Looking for songs saved twice")
                            .monospacedDigit()
                        if library.toCheck > 0 {
                            ProgressView(value: Double(library.checked), total: Double(library.toCheck))
                        } else {
                            ProgressView()
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
            }
            if library.groups.isEmpty, !library.isChecking, !library.looking {
                ContentUnavailableView("No duplicates", systemImage: "square.on.square",
                    description: Text("Songs saved more than once show here."))
                    .listRowBackground(Color.clear)
            }
            ForEach(library.groups) { group in
                groupSection(group)
                ListActionSection {
                    Button("Keep Selected") { library.keepSelected(in: group) }
                        .buttonStyle(.universal)
                        .disabled(group.archive.isEmpty)
                } footer: {
                    EmptyView()
                }
            }
            if !library.groups.isEmpty {
                Section {
                } footer: {
                    Text("Copies you don't keep go to Deleted Songs, where you can put them back. Versions that sound different never show here.")
                }
            }
        }
        .listBoxGap()
        .navigationTitle("Duplicates")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .toolbar {
            if library.archiveCount > 0 {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Review") { reviewing = true }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Keep Best") { library.keepBest() }
                }
            }
        }
        .navigationDestination(isPresented: $reviewing) { DuplicateReviewView() }
        .task { library.refresh() }
    }

    private func groupSection(_ group: DuplicateFinder.Group) -> some View {
        Section {
            ForEach(group.ids, id: \.self) { id in
                DuplicateCopyRow(id: id, isBest: id == group.ids.first, picked: group.kept.contains(id))
                    .onTapGesture {
                        var kept = group.kept
                        if kept.contains(id) { kept.remove(id) } else { kept.insert(id) }
                        library.choose(kept, in: group)
                    }
            }
        } header: {
            HStack {
                Text(library.tracks[group.ids[0]]?.title ?? "")
                if group.ids.count >= 10 {
                    Text(DuplicateText.copies(group.ids.count))
                }
            }
        }
    }
}

struct DuplicateOfferSheet: View {
    @ObservedObject private var library = DuplicateLibrary.shared
    @State private var reviewing = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Text("\(DuplicateText.songs(library.groups.count)) saved more than once. The best copy of each stays; these \(library.archiveCount) go to Deleted Songs (\(DuplicateText.size(library.archiveBytes))).")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                List {
                    ForEach(library.groups.flatMap(\.archive), id: \.self) { id in
                        DuplicateCopyRow(id: id, title: library.tracks[id]?.title)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                HStack(spacing: 10) {
                    Button("Review") { reviewing = true }
                        .buttonStyle(.glassPill)
                    Button("Keep Best") { library.keepBest() }
                        .buttonStyle(.glassPill)
                }
                .padding(.horizontal, 16)
                Text("Swipe down to do this later in Queue.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
            .padding(.bottom, 8)
            .navigationTitle("Duplicates Found")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $reviewing) { DuplicateReviewView() }
        }
        .tint(nil)
        .sheetHeights([.medium, .large])
    }
}

extension View {
    func duplicateOffer() -> some View {
        modifier(DuplicateOffer())
    }
}

private struct DuplicateOffer: ViewModifier {
    @ObservedObject private var library = DuplicateLibrary.shared

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: Binding(
                get: { library.offerShown },
                set: { if !$0 { library.offerDismissed() } }
            )) {
                DuplicateOfferSheet()
            }
            .task { library.refresh() }
    }
}

struct DuplicateReviewView: View {
    @ObservedObject private var library = DuplicateLibrary.shared
    @State private var review = DuplicateFinder.Review([])
    @State private var started = false

    var body: some View {
        VStack(spacing: 16) {
            if review.cards.isEmpty || review.done {
                ContentUnavailableView("All reviewed", systemImage: "checkmark.circle",
                    description: Text("Copies you swiped left are in Deleted Songs."))
            } else {
                Text("\(review.shown) of \(review.cards.count)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                ZStack {
                    if let next = review.next {
                        DuplicateCard(id: next)
                            .scaleEffect(0.94)
                    }
                    if let current = review.current {
                        DuplicateCard(id: current)
                            .swipeDeckCard { keep in decide(keep: keep) }
                            .id(current)
                    }
                }
                .padding(.horizontal, 32)
                HStack {
                    Label("Archive", systemImage: "chevron.left")
                    Spacer()
                    Label("Keep", systemImage: "chevron.right")
                        .labelStyle(TrailingIconLabel())
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
        .navigationTitle("Review")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !review.done {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Keep Best") {
                        library.archive(review.remaining)
                        review = DuplicateFinder.Review([])
                    }
                }
            }
        }
        .onAppear {
            guard !started else { return }
            started = true
            review = DuplicateFinder.Review(library.groups)
        }
    }

    private func decide(keep: Bool) {
        guard let card = review.current else { return }
        review.decide(keep: keep)
        if !keep { library.archive([card]) }
    }
}

private struct TrailingIconLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.title
            configuration.icon
        }
    }
}

struct DuplicateCard: View {
    @ObservedObject private var library = DuplicateLibrary.shared
    let id: String

    var body: some View {
        let item = library.tracks[id]
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                ArtworkView(url: item?.artworkURL, size: geo.size.width, cornerRadius: 18)
            }
            .aspectRatio(1, contentMode: .fit)
            Text(item?.title ?? "")
                .font(.title2.weight(.semibold))
                .lineLimit(1)
                .padding(.top, 8)
            Text(item?.albumTitle ?? "")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(DuplicateText.detail(id, in: library))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}
