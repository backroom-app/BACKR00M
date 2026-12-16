extension View {
    func panelSheetHeights() -> some View {
        presentationDetents([.medium, .large]).coversBars()
    }
}
private struct FittedSheetHeights: ViewModifier {
    func body(content: Content) -> some View { content.coversBars() }
}
enum FittedSheet {
    static func present() {
        host.rootView = AnyView(page.coversBars())
        top.present(host, animated: true)
    }
}
