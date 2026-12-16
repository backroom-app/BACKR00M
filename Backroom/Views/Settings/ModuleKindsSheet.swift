import SwiftUI

struct ModuleKindsSheet: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Design.Space.l) {
                Text("What the Icons Mean")
                    .font(.title3.weight(.semibold))
                Text("Order matters: modules higher up are asked first.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                ForEach(ModuleKind.allCases, id: \.self) { kind in
                    entry(icon: kind.help.icon, title: kind.help.title, lines: [kind.help.does, kind.help.cannot])
                }
                entry(icon: ModuleKind.rulesIcon, title: ModuleKind.rulesTitle, lines: ModuleKind.rules)
            }
            .padding(.horizontal, Design.Space.xxxl)
            .padding(.vertical, Design.Space.xxxl)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .fittedSheetHeights()
    }

    private func entry(icon: String, title: String, lines: [String]) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Design.Space.ml) {
            Image(icon: icon)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: Design.Space.xs) {
                Text(title)
                    .font(.headline)
                ForEach(lines, id: \.self) { line in
                    Text(line)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
