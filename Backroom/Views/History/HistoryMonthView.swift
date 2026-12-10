import SwiftUI

struct HistoryMonthView: View {
    @Binding var month: Date
    let active: Set<Date>
    @Binding var selected: Date?
    private let calendar = Calendar.current

    private var monthStart: Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: month)) ?? month
    }

    private var cells: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: monthStart) else { return [] }
        let weekday = calendar.component(.weekday, from: monthStart)
        let lead = (weekday - calendar.firstWeekday + 7) % 7
        let days = range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: monthStart) }
        return Array(repeating: nil, count: lead) + days.map { Optional($0) }
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(monthStart.formatted(.dateTime.month(.wide).year()))
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                stepButton("chevron.left", label: "Previous Month", by: -1)
                stepButton("chevron.right", label: "Next Month", by: 1)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                ForEach(Array(cells.enumerated()), id: \.offset) { _, date in
                    if let date {
                        dayCell(date)
                    } else {
                        Color.clear.frame(height: 36)
                    }
                }
            }
        }
        .padding(.vertical, 6)
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    private func stepButton(_ icon: String, label: String, by step: Int) -> some View {
        Button {
            month = calendar.date(byAdding: .month, value: step, to: monthStart) ?? month
        } label: {
            Image(icon: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .glassEffect(.regular.interactive(), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func dayCell(_ date: Date) -> some View {
        let day = calendar.startOfDay(for: date)
        let listened = active.contains(day)
        let isSelected = selected == day
        return Button {
            selected = day
        } label: {
            VStack(spacing: 2) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.callout.weight(listened ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color.black : listened ? Color.white : Color.secondary)
                    .frame(width: 32, height: 28)
                    .background { if isSelected { Circle().fill(.white) } }
                Circle()
                    .fill(listened ? Color.white : Color.clear)
                    .frame(width: 4, height: 4)
            }
            .frame(height: 36)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(date.formatted(date: .complete, time: .omitted) + (listened ? ", listened" : ""))
    }
}
