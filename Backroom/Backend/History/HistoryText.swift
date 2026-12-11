import Foundation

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

    static func minutes(_ seconds: TimeInterval) -> Int {
        max(1, Int((seconds / 60).rounded()))
    }

    static func duration(_ seconds: TimeInterval) -> String {
        let minutes = minutes(seconds)
        return minutes >= 60 ? "\(minutes / 60) hr \(minutes % 60) min" : "\(minutes) min"
    }

    static func numbers(_ session: ListeningSession, artists: Int) -> [(value: String, label: String)] {
        [("\(minutes(session.heard))", "Minutes"), ("\(session.plays.count)", "Played"), ("\(artists)", "Artists"), ("\(session.queue.count)", "In Queue")]
    }

    static func span(_ start: Date, _ end: Date, now: Date = Date(), calendar: Calendar = .current) -> String {
        let last = calendar.isDate(start, inSameDayAs: end) ? time(end) : stamp(end, now: now, calendar: calendar)
        return "\(stamp(start, now: now, calendar: calendar)) to \(last)"
    }

    static func sessionLine(_ header: SessionHeader) -> String {
        [time(header.startedAt), OperationText.songs(header.songs), duration(header.heard)].joined(separator: " · ")
    }

    static func queueLeft(hasCurrent: Bool, upNext: Int) -> (title: String, note: String?) {
        ("Left in Queue", hasCurrent || upNext > 0 ? nil : "Nothing was left in the queue.")
    }

    static func continued(_ header: SessionHeader, parent: SessionHeader?, places: Bool = false) -> String? {
        guard header.parent != nil else { return nil }
        guard let parent else { return "Resumed from an earlier session" }
        let when = shortDay(parent.startedAt)
        let title = SessionCalendar.title(parent, places: places)
        return title == SessionCalendar.title(header, places: places) ? "Resumed from \(when)" : "Resumed from \(title), \(when)"
    }
}
