import SwiftUI

struct AlbumActionRow<Third: View>: View {
    let hasThird: Bool
    let onPlay: () -> Void
    let onShuffle: () -> Void
    @ViewBuilder let third: () -> Third

    var body: some View {
        HStack(spacing: 14.33) {
            if hasThird {
                CircleActionButton(icon: "shuffle", action: onShuffle)
                ActionPill(icon: "play.fill", title: "Play", action: onPlay)
            } else {
                ActionPill(icon: "shuffle", title: "Shuffle", transparent: true, action: onShuffle)
                ActionPill(icon: "play.fill", title: "Play", transparent: true, action: onPlay)
            }
            third()
        }
    }
}

/// Dark circular header action (shuffle / download / +): 48pt circle,
/// control-background fill, white glyph — the trace's side buttons.
extension View {
    func actionGlass<S: Shape>(in shape: S) -> some View {
        glassEffect(.clear.interactive(), in: shape)
    }

    func removeDownloadsDialog(isPresented: Binding<Bool>,
                               onlyRemoveDownload: @escaping () -> Void,
                               deleteFromLibrary: (() -> Void)?) -> some View {
        confirmationDialog(
            "Do you want to remove this album from your downloads or delete it from your library?",
            isPresented: isPresented,
            titleVisibility: .visible
        ) {
            Button("Only Remove Download", role: .destructive, action: onlyRemoveDownload)
            if let deleteFromLibrary {
                Button("Delete from Library", role: .destructive, action: deleteFromLibrary)
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

struct EraActionRow: View {
    let items: [MediaItem]
    let downloadItems: [MediaItem]
    let onDownload: () -> Void
    @ObservedObject private var downloader = OfflineDownloadManager.shared
    @State private var confirmRemove = false

    var body: some View {
        let phase = AlbumDownloads.phase(downloadItems)
        AlbumActionRow(
            hasThird: true,
            onPlay: { StartPlayback.album(items, shuffled: false) },
            onShuffle: { StartPlayback.album(items, shuffled: true) }
        ) {
            AlbumDownloadControl(phase: phase, fraction: AlbumDownloads.fraction(downloadItems)) {
                switch phase {
                case .downloaded: confirmRemove = true
                case .idle: onDownload()
                case .estimating, .downloading: break
                }
            }
            .removeDownloadsDialog(isPresented: $confirmRemove,
                                   onlyRemoveDownload: removeDownloads,
                                   deleteFromLibrary: nil)
        }
    }

    private func removeDownloads() {
        let ids = downloadItems.map(\.id)
        Task { await AlbumOfflineCopies.remove(ids) }
    }
}

struct ListActionSection<Content: View, Footer: View>: View {
    var header: String?
    var padded: Bool
    let content: () -> Content
    let footer: () -> Footer

    init(header: String? = nil, padded: Bool = false,
         @ViewBuilder content: @escaping () -> Content,
         @ViewBuilder footer: @escaping () -> Footer) {
        self.header = header
        self.padded = padded
        self.content = content
        self.footer = footer
    }

    var body: some View {
        let inset: CGFloat = padded ? 8 : 0
        Section {
            content()
                .frame(maxWidth: .infinity)
                .listRowInsets(EdgeInsets(top: 0, leading: inset, bottom: 0, trailing: inset))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
        } header: {
            if let header { Text(header) }
        } footer: {
            footer()
        }
        .listSectionSpacing(.compact)
    }
}

extension View {
    func boxAboveAction() -> some View {
        listSectionSpacing(.custom(10))
    }
}

extension ListActionSection where Footer == Text? {
    init(header: String? = nil, footer: String?, padded: Bool = false,
         @ViewBuilder content: @escaping () -> Content) {
        self.init(header: header, padded: padded, content: content) { footer.map { Text($0) } }
    }
}

extension ListActionSection where Footer == EmptyView {
    init(header: String? = nil, padded: Bool = false,
         @ViewBuilder content: @escaping () -> Content) {
        self.init(header: header, padded: padded, content: content) { EmptyView() }
    }
}

struct CircleActionButton: View {
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            // 19pt, not 17: the reference's shuffle glyph inks out at
            // 22.67 x 18.00pt against our 20.33 x 16.33pt at 17pt (same
            // 1.11x on both axes), so 17 left the glyph visibly small in
            // its 48pt circle.
            Image(systemName: icon)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .actionGlass(in: Circle())
        }
        .buttonStyle(.plain)
    }
}

struct ActionPill: View {
    let icon: String
    let title: String
    var transparent = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            // Traced against the 2026-10-27 reference: the pill's whole ink
            // run (glyph + "Play") is 53pt wide and 16.67pt tall, which
            // lands at 18pt semibold — 20pt overshot it by ~2pt per glyph
            // (owner: "spacing and font size" on this row).
            // 17.5, not 18: the ink run measured 168.30-223.30 (55.00) against
            // the reference's 169.30-222.30 (53.00) — the glyph 13.70 vs
            // 13.40 and "Play" 33.00 vs 31.30 — so a centred 18pt block was
            // 1pt out on each side (owner: play button too far right).
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 17.3, weight: .semibold))
                Text(title)
                    .font(.system(size: 17.3, weight: .semibold))
            }
            .foregroundStyle(transparent ? .white : .black)
            .frame(width: 160, height: 48)
            .background(transparent ? Color.clear : Color.white, in: Capsule())
            .actionGlass(in: Capsule())
        }
        .buttonStyle(.plain)
    }
}
