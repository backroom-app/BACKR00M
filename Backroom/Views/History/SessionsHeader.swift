import SwiftUI

struct SessionsHeaderShown: Equatable {
    let mode: HistorySessionsView.Mode
    let artist: String?
    let order: HistorySessionsView.Order
    let artistNames: [String]
    let month: Date
    let activeDays: Set<Date>
    let day: Date?
    let graphDays: [StatsDay]
    let window: PlayHistoryStore.StatsWindow
    let picked: StatsDay?
}

struct SessionsPinnedHeader: View, Equatable {
    struct Actions {
        let artist: (String?) -> Void
        let order: (HistorySessionsView.Order) -> Void
        let mode: (HistorySessionsView.Mode) -> Void
        let month: (Date) -> Void
        let day: (Date?) -> Void
        let window: (PlayHistoryStore.StatsWindow) -> Void
        let bar: (StatsDay?) -> Void
    }

    let shown: SessionsHeaderShown
    let actions: Actions

    nonisolated static func == (lhs: Self, rhs: Self) -> Bool { lhs.shown == rhs.shown }

    var body: some View {
        VStack(spacing: 8) {
            SessionFilters(artist: binding(shown.artist, actions.artist), order: binding(shown.order, actions.order),
                           mode: binding(shown.mode, actions.mode), artistNames: shown.artistNames)
            if shown.mode == .calendar {
                HistoryMonthView(month: binding(shown.month, actions.month), active: shown.activeDays,
                                 selected: binding(shown.day, actions.day))
            } else {
                HistoryActivityGraph(days: shown.graphDays, window: binding(shown.window, actions.window),
                                     picked: binding(shown.picked, actions.bar))
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .background(Color.black)
    }

    private func binding<Value>(_ value: Value, _ set: @escaping (Value) -> Void) -> Binding<Value> {
        Binding(get: { value }, set: set)
    }
}

struct SessionFilters: View {
    @Binding var artist: String?
    @Binding var order: HistorySessionsView.Order
    @Binding var mode: HistorySessionsView.Mode
    let artistNames: [String]

    var body: some View {
        HStack(spacing: 8) {
            Menu {
                Picker("Artist", selection: $artist) {
                    Text("All Artists").tag(String?.none)
                    ForEach(artistNames.prefix(60), id: \.self) { Text($0).tag(String?.some($0)) }
                }
            } label: {
                FilterPill(text: artist ?? "All Artists", fills: true)
            }
            Menu {
                Picker("Order", selection: $order) {
                    ForEach(HistorySessionsView.Order.allCases) { Text(orderTitle($0)).tag($0) }
                }
            } label: {
                FilterPill(text: orderTitle(order), fills: true)
            }
            Menu {
                Picker("View", selection: $mode) {
                    ForEach(HistorySessionsView.Mode.allCases) { Label($0.rawValue, icon: $0.icon).tag($0) }
                }
            } label: {
                FilterPill(text: mode.rawValue, fills: true)
            }
        }
    }

    private func orderTitle(_ order: HistorySessionsView.Order) -> String {
        order == .listening && artist != nil ? "Most \(artist ?? "") Listening" : order.rawValue
    }
}

struct FilterPill: View {
    let text: String
    var icon: String?
    var fills = false

    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(icon: icon)
                    .font(.caption2.weight(.semibold))
            }
            Text(text)
                .font(.footnote.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            Image(icon: "chevron.down")
                .font(.caption2.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, fills ? 10 : 12)
        .frame(maxWidth: fills ? .infinity : nil, minHeight: 32)
        .background(Capsule().fill(Color(uiColor: .tertiarySystemFill)))
    }
}
