import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    #if DEBUG
    /// Print every row's kind, title and explicitness to stderr.
    func dumpRowsIfAsked() {
        guard UserDefaults.standard.bool(forKey: "dumpRows") else { return }
        var lines = ["[ROWS] \(catalog.rows.count) rows, suggestions \(catalog.suggestions):"]
        for (index, row) in catalog.rows.enumerated() {
            switch row {
            case .song(let item):
                lines.append("  \(index): song \(item.title) — \(item.artistName)")
            case .album(let album):
                lines.append("  \(index): album \(album.title) explicit=\(album.isExplicit) id=\(album.albumID)")
            case .ranked(let item):
                lines.append("  \(index): ranked kind=\(item.kind) explicit=\(item.isExplicit) \(item.title) — \(item.subtitle)")
            }
        }
        FileHandle.standardError.write(Data((lines.joined(separator: "\n") + "\n").utf8))
    }
    #endif

    #if DEBUG
    /// Keep the rig's posed rows in place. Comparing ids stops it looping: once
    /// the posed set is what `rows` already holds, this does nothing.
    func reposeSnapshotRowsIfPosed() {
        guard let posed = UserDefaults.standard.string(forKey: "snapshotRows"),
              !posed.isEmpty else { return }
        let target = snapshotRows(from: posed)
        if catalog.rows.map(\.id) != target.map(\.id) {
            catalog.setRowsForSnapshot(target)
        }
    }

    /// Parse `-snapshotRows "title|subtitle|E;title|subtitle"` into posed rows,
    /// so the rig can put the trace's own strings in our rows. Debug only.
    private func snapshotRows(from spec: String) -> [SearchService.SearchRow] {
        spec.split(separator: ";").compactMap { row -> SearchService.SearchRow? in
            let fields = row.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard let title = fields.first, !title.isEmpty else { return nil }
            return .album(OnlineAlbum(
                provider: .itunes,
                albumID: "posed.\(title)",
                title: title,
                artistName: "",
                artworkURL: nil,
                trackCount: nil,
                year: nil,
                isExplicit: fields.count > 2 && fields[2].uppercased() == "E"
            ))
        }
    }
    #endif
}
