import SwiftUI

struct StatNumber: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.title2.weight(.bold))
                .fontDesign(.rounded)
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}

struct StatsSectionTitle: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.title3.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, StatsLook.gutter)
    }
}

struct StatsRow<Trailing: View>: View {
    var icon: String?
    let title: String
    var detail: String?
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            if let icon {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .frame(width: 28)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                if let detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            trailing
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, StatsLook.rowPadding)
        .padding(.horizontal, StatsLook.gutter)
        .contentShape(Rectangle())
    }
}

extension StatsRow where Trailing == EmptyView {
    init(icon: String? = nil, title: String, detail: String? = nil) {
        self.init(icon: icon, title: title, detail: detail) { EmptyView() }
    }
}

struct StatsShareBar: View {
    let share: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.12))
                Capsule()
                    .fill(.white.opacity(0.85))
                    .frame(width: max(share > 0 ? 4 : 0, geo.size.width * min(1, max(0, share))))
            }
        }
        .frame(height: 4)
        .accessibilityHidden(true)
    }
}

enum StatsLook {
    static let gutter: CGFloat = 20
    static let rowPadding: CGFloat = 10
    static let sectionSpacing: CGFloat = 22
}
