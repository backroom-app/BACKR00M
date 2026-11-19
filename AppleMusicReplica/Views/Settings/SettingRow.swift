import SwiftUI

struct SettingRow<Content: View>: View {
    @ObservedObject private var mod = ModSettings.shared
    var title: String?
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title)
            }
            content
        }
        .padding(.vertical, 4)
        .tint(mod.accentColor)
    }
}

struct RowChevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
    }
}
