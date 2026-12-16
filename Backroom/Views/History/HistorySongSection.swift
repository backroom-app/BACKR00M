import SwiftUI

struct HistorySongLine {
    let id: String
    var detail: String?
}

struct HistorySongMark {
    let icon: String
    let tone: Color
    let hint: String

    static func added(_ hint: String) -> HistorySongMark {
        HistorySongMark(icon: "plus", tone: Palette.success, hint: hint)
    }

    static func removed(_ hint: String) -> HistorySongMark {
        HistorySongMark(icon: "minus", tone: Palette.removed, hint: hint)
    }
}

struct HistorySongAction {
    let title: String
    let short: String
    let icon: String
    let tone: Color
    let perform: @MainActor () -> Void
}

struct HistorySongSection: View {
    let title: String
    let lines: [HistorySongLine]
    let preview: Int
    @Binding var expanded: Bool
    var mark: HistorySongMark?
    var note: String?
    let item: (String) -> MediaItem?
    let isAvailable: (String) -> Bool
    var action: (String) -> HistorySongAction? = { _ in nil }

    var body: some View {
        if !lines.isEmpty || note != nil {
            Section {
                ForEach(Array(shown.enumerated()), id: \.offset) { offset, line in
                    row(line)
                        .pictureBoxRow(.historyRow, .of(offset, count: shown.count, more: note != nil))
                }
                if let note {
                    Text(note)
                        .foregroundStyle(.secondary)
                        .pictureBoxRow(.historyRow, shown.isEmpty ? .only : .last)
                }
            } header: {
                HStack {
                    Text(title)
                    Spacer(minLength: 8)
                    if !lines.isEmpty { Text(OperationText.songs(lines.count)) }
                }
            } footer: {
                if HistoryPreview.hasMore(lines.count, preview: preview) {
                    ShowAllButton(count: lines.count, expanded: $expanded)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private var shown: [HistorySongLine] {
        HistoryPreview.shown(lines, preview: preview, expanded: expanded)
    }

    @ViewBuilder private func row(_ line: HistorySongLine) -> some View {
        let content = HStack(spacing: 10) {
            if let mark {
                Image(icon: mark.icon)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(mark.tone)
                    .frame(width: 16)
            }
            HistorySongRow(item: item(line.id), fallbackTitle: "Unknown Song", detail: line.detail,
                           available: isAvailable(line.id))
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint(mark?.hint ?? "")
        if let action = action(line.id) {
            content
                .contextMenu {
                    Button(action.title, icon: action.icon) { action.perform() }
                }
                .songSwipeActions(add: SongSwipeAdd(title: action.short, icon: action.icon, tint: action.tone,
                                                    perform: { action.perform() }), delete: nil)
        } else {
            content
        }
    }
}
