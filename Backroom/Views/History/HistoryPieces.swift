import SwiftUI

enum HistoryText {
    static func day(_ date: Date, now: Date = Date(), calendar: Calendar = .current) -> String {
        if calendar.isDateInToday(date) { return "Today" }
        if calendar.isDateInYesterday(date) { return "Yesterday" }
        let sameYear = calendar.component(.year, from: date) == calendar.component(.year, from: now)
        let style = Date.FormatStyle().weekday(.wide).month(.abbreviated).day()
        return sameYear ? date.formatted(style) : date.formatted(style.year())
    }

    static func shortDay(_ date: Date, now: Date = Date(), calendar: Calendar = .current) -> String {
        if calendar.isDateInToday(date) { return "today" }
        if calendar.isDateInYesterday(date) { return "yesterday" }
        let sameYear = calendar.component(.year, from: date) == calendar.component(.year, from: now)
        let style = Date.FormatStyle().month(.wide).day()
        return sameYear ? date.formatted(style) : date.formatted(style.year())
    }

    static func stamp(_ date: Date, now: Date = Date(), calendar: Calendar = .current) -> String {
        let sameYear = calendar.component(.year, from: date) == calendar.component(.year, from: now)
        let day = sameYear ? date.formatted(.dateTime.month(.abbreviated).day()) : date.formatted(.dateTime.month(.abbreviated).day().year())
        return "\(day) · \(time(date))"
    }

    static func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    static func duration(_ seconds: TimeInterval) -> String {
        let minutes = max(1, Int((seconds / 60).rounded()))
        return minutes >= 60 ? "\(minutes / 60) hr \(minutes % 60) min" : "\(minutes) min"
    }

    static func sessionLine(_ header: SessionHeader) -> String {
        [time(header.startedAt), OperationText.songs(header.songs), duration(header.heard)].joined(separator: " · ")
    }

    static func continued(_ header: SessionHeader, in all: [SessionHeader]) -> String? {
        guard let parentID = header.parent else { return nil }
        guard let parent = all.first(where: { $0.id == parentID }) else { return "Continued from an earlier session" }
        return "Continued from \(SessionCalendar.title(parent)), \(shortDay(parent.startedAt))"
    }
}

struct HistorySongRow: View {
    let item: MediaItem?
    let fallbackTitle: String
    var detail: String?
    var available = true

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(url: available ? item?.artworkURL : nil, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(item?.displayTitle ?? fallbackTitle)
                    .font(.body)
                    .foregroundStyle(available ? Color.primary : Color.secondary)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            if let length = SongLength.text(item?.duration) {
                Text(length)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
        .saturation(available ? 1 : 0)
        .accessibilityElement(children: .combine)
        .accessibilityHint(available ? "" : "Unavailable")
    }

    private var subtitle: String {
        var parts: [String] = []
        if let artist = item?.displayArtist, !artist.isEmpty { parts.append(artist) }
        if !available { parts.append("Unavailable") }
        if let detail { parts.append(detail) }
        return parts.isEmpty ? " " : parts.joined(separator: " · ")
    }
}

struct SessionRow: View {
    let header: SessionHeader
    let artwork: MediaItem?
    let continuedFrom: String?
    var isNow = false
    let onResume: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(url: artwork?.artworkURL, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(isNow ? "Listening Now" : SessionCalendar.title(header))
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text(HistoryText.sessionLine(header))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                if let continuedFrom {
                    Label { Text(continuedFrom) } icon: { Image(icon: "arrow.turn.down.right") }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            if !isNow {
                Button(action: onResume) {
                    Image(icon: "play.circle")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Resume this session")
            }
        }
        .contentShape(Rectangle())
    }
}

struct UndoBar: View {
    private let history = HistoryStore.shared
    @State private var problem: String?
    static let shownFor: TimeInterval = 8

    var body: some View {
        Group {
            if let offer = history.undoOffer {
                let ends = offer.at.addingTimeInterval(Self.shownFor)
                TimelineView(.explicit([ends])) { context in
                    if context.date < ends {
                        bar(offer)
                    }
                }
                .id(offer.id)
            }
        }
        .alert("Couldn't Undo", isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(problem ?? "")
        }
    }

    private func bar(_ offer: HistoryStore.UndoOffer) -> some View {
        HStack(spacing: 12) {
            Image(icon: "arrow.uturn.backward")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(offer.text)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
                .lineLimit(1)
            Spacer(minLength: 8)
            Button("Undo") {
                Task {
                    let outcome = await history.undo(offer.id)
                    if case .done = outcome {} else { problem = outcome.message }
                }
                history.undoOffer = nil
            }
            .buttonStyle(.universalCompact)
        }
        .padding(.leading, 18)
        .padding(.trailing, 8)
        .padding(.vertical, 8)
        .glassEffect(.regular.interactive(), in: .capsule)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .accessibilityElement(children: .contain)
    }
}

struct ShowAllButton: View {
    let count: Int
    @Binding var expanded: Bool

    var body: some View {
        Button(expanded ? "Show Less" : "Show All \(count)") { expanded.toggle() }
            .buttonStyle(.universalCompact)
    }
}

enum HistoryOutcomeAlert {
    static func title(_ outcome: HistoryStore.Outcome) -> String {
        switch outcome {
        case .done: "Done"
        case .nothing: "Nothing to Change"
        case .failed: "Couldn't Change It"
        }
    }
}
