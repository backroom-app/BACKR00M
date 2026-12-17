import SwiftUI

extension View {
    func moduleServersAsk() -> some View {
        modifier(ModuleServersAsk())
    }
}

private struct ModuleServersAsk: ViewModifier {
    @ObservedObject private var registry = ModuleRegistry.shared

    func body(content: Content) -> some View {
        content.sheet(item: Binding(
            get: { registry.asking },
            set: { if $0 == nil, let module = registry.asking { registry.answer(module, allowed: false) } })
        ) { module in
            ModuleReviewSheet(module: module) { registry.answer(module, allowed: true) }
        }
    }
}
