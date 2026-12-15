import SwiftUI

struct ModuleReviewSheet: View {
    let module: ModuleRegistry.PendingModule
    let onInstall: () -> Void

    var body: some View {
        SheetBottomStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Design.Space.m) {
                    VStack(alignment: .leading, spacing: Design.Space.xs) {
                        Text("Install \(module.info.name)?")
                            .font(.title3.weight(.semibold))
                        if let author = module.info.author, !author.isEmpty {
                            Text(author)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    ForEach(module.review.lines, id: \.self) { line in
                        Text(line)
                            .font(.subheadline)
                            .foregroundStyle(module.review.changes.contains(line) ? .primary : .secondary)
                    }
                }
                .padding(.horizontal, Design.Space.xxxl)
                .padding(.top, Design.Space.xxxl)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
        } footer: {
            Button("Install", action: onInstall)
                .buttonStyle(.glassPill)
        }
        .fittedSheetHeights()
    }
}
