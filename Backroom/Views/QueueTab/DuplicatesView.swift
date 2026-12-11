import SwiftUI

enum DuplicateText {
    static func size(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }

    @MainActor
    static func detail(_ id: String, in library: DuplicateLibrary) -> String {
        let info = library.info[id]
        return [info?.quality, SongLength.text(library.tracks[id]?.duration), info.map { size($0.bytes) }]
            .compactMap { $0 }
            .joined(separator: " · ")
    }

    static func going(_ count: Int) -> String {
        count == 1 ? "1 copy goes" : "these \(count) go"
    }

    static func songs(_ count: Int) -> String {
        count == 1 ? "1 song is" : "\(count) songs are"
    }
}

struct DuplicateCopyRow: View {
    @ObservedObject private var library = DuplicateLibrary.shared
    let id: String

    var body: some View {
        let item = library.tracks[id]
        HStack(spacing: Design.Space.l) {
            ArtworkView(url: item?.artworkURL, size: 44)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(item?.title ?? "")
                    .font(.body.weight(.medium))
                    .lineLimit(1)
                Text(DuplicateText.detail(id, in: library))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
    }
}

struct DuplicatesView: View {
    var body: some View {
        DuplicateOverview(inSheet: false)
            .hidesToolbarBackground()
            .task { DuplicateLibrary.shared.refresh() }
    }
}

struct DuplicateOverview: View {
    let inSheet: Bool
    @ObservedObject private var library = DuplicateLibrary.shared
    @State private var reviewing = false
    @State private var atTop = true
    @State private var atBottom = false

    var body: some View {
        ZStack {
            if library.archiveCount == 0 {
                empty
            } else if inSheet {
                SheetBottomStack {
                    found
                } footer: {
                    VStack(spacing: Design.Space.l) {
                        Text("Swipe down to do this later in Queue.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                        buttons
                    }
                }
            } else {
                found
                    .floatingRowBelowContent { buttons }
            }
        }
        .navigationTitle(inSheet ? "Duplicates Found" : "Duplicates")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $reviewing) { DuplicateReviewView() }
    }

    @ViewBuilder
    private var empty: some View {
        if library.isChecking || library.looking {
            VStack(spacing: Design.Space.m) {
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
            .padding(.horizontal, Design.QueueTab.duplicateEmptyInset)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ContentUnavailableView("No duplicates", icon: "square.on.square",
                description: Text("Songs saved more than once show here."))
        }
    }

    private var found: some View {
        VStack(alignment: .leading, spacing: Design.Space.l) {
            Text("\(DuplicateText.songs(library.found.count)) saved more than once. The best copy of each stays; \(DuplicateText.going(library.archiveCount)) to Deleted Songs (\(DuplicateText.size(library.archiveBytes))).")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.horizontal, Design.Page.side)
            List {
                ForEach(library.groups.flatMap(\.archive), id: \.self) { id in
                    DuplicateCopyRow(id: id)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .scrollEdgeTracker { top, bottom in
                atTop = top
                atBottom = bottom
            }
            .mask(ListFadeMask(atTop: atTop, atBottom: atBottom))
        }
    }

    private var buttons: some View {
        HStack(spacing: Design.Space.ml) {
            Button("Review") { reviewing = true }
                .buttonStyle(.glassPill)
            Button("Keep Best") {
                Haptics.success()
                library.keepBest()
            }
            .buttonStyle(.glassPill)
        }
    }
}

struct DuplicateOfferSheet: View {
    var body: some View {
        NavigationStack {
            DuplicateOverview(inSheet: true)
        }
        .tint(nil)
        .fittedSheetHeights()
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
            .task { library.refresh(offering: true) }
    }
}

struct DuplicateReviewView: View {
    @ObservedObject private var library = DuplicateLibrary.shared
    @State private var review = DuplicateFinder.Review([])
    @State private var started = false

    var body: some View {
        VStack(spacing: Design.Space.xl) {
            if review.cards.isEmpty || review.done {
                ContentUnavailableView("All reviewed", icon: "checkmark.circle",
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
                .padding(.horizontal, Design.QueueTab.duplicateReviewInset)
                .zIndex(1)
                HStack {
                    Label("Archive", icon: "chevron.left")
                    Spacer()
                    Label("Keep", icon: "chevron.right")
                        .labelStyle(TrailingIconLabel())
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.horizontal, Design.QueueTab.duplicateReviewInset)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, Design.Space.m)
        .navigationTitle("Review")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !review.done {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Keep Best") {
                        Haptics.success()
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
        if keep { library.keep(card) } else { library.archive([card]) }
        if review.done { Haptics.success() }
    }
}

private struct TrailingIconLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Design.Space.xs) {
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
        VStack(alignment: .leading, spacing: Design.Space.s) {
            GeometryReader { geo in
                ArtworkView(url: item?.artworkURL, size: geo.size.width, fit: Self.artFit(geo.size.width))
            }
            .aspectRatio(1, contentMode: .fit)
            Text(item?.title ?? "")
                .font(.title2.weight(.semibold))
                .lineLimit(1)
                .padding(.top, Design.Space.m)
            Text(item?.albumTitle ?? "")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(DuplicateText.detail(id, in: library))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(Design.Space.xl)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: Design.QueueTab.duplicateCardCorner, style: .continuous))
    }

    static func artFit(_ side: CGFloat) -> PictureFit {
        guard CornerLook.shared.snug else { return .alone }
        return .nested(corner: Picture.nest(side, .alone, padding: Design.Space.xl, container: Design.QueueTab.duplicateCardCorner).picture)
    }
}
