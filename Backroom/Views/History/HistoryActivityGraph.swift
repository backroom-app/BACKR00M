import SwiftUI

struct HistoryActivityGraph: View {
    let days: [StatsDay]
    @Binding var window: PlayHistoryStore.StatsWindow
    @Binding var picked: StatsDay?

    private var maxSeconds: Double { max(days.map(\.seconds).max() ?? 0, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(picked.map { HistoryText.duration($0.seconds) + " listened" } ?? "Tap a bar to jump to it")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Menu {
                    Picker("Period", selection: $window) {
                        ForEach(PlayHistoryStore.StatsWindow.allCases) { Text($0.rawValue).tag($0) }
                    }
                } label: {
                    FilterPill(text: window.shortLabel, icon: "calendar")
                }
            }
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(days) { day in
                    Button {
                        picked = day
                    } label: {
                        VStack(spacing: 0) {
                            Spacer(minLength: 0)
                            UnevenRoundedRectangle(topLeadingRadius: 2, topTrailingRadius: 2)
                                .fill(picked?.id == day.id ? Color.white : Color(uiColor: .systemGray4))
                                .frame(height: max(3, 110 * CGFloat(day.seconds / maxSeconds)))
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(HistoryText.day(day.start)), \(HistoryText.duration(day.seconds))")
                }
            }
            .frame(height: 110)
            if let first = days.first, let last = days.last {
                HStack {
                    Text(first.start.formatted(Date.FormatStyle().month(.abbreviated).day()))
                    Spacer()
                    Text(last.end.formatted(Date.FormatStyle().month(.abbreviated).day()))
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}
