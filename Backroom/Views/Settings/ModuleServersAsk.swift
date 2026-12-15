import SwiftUI

extension View {
    func moduleServersAsk() -> some View {
        modifier(ModuleServersAsk())
    }
}

private struct ModuleServersAsk: ViewModifier {
    @ObservedObject private var registry = ModuleRegistry.shared

    func body(content: Content) -> some View {
        content.alert(
            registry.hostAsks.first.map { "Allow “\($0.name)” to connect to these servers?" } ?? "",
            isPresented: Binding(get: { !registry.hostAsks.isEmpty }, set: { _ in }),
            presenting: registry.hostAsks.first
        ) { ask in
            Button("Don't Allow", role: .cancel) { registry.answer(ask, allowed: false) }
            Button("Allow") { registry.answer(ask, allowed: true) }
        } message: { ask in
            Text(((ask.verified ? [] : ["Unverified", ""]) + ask.hosts).joined(separator: "\n"))
        }
    }
}
