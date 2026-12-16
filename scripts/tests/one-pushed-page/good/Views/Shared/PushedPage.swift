struct PushedPage: ViewModifier {
    func body(content: Content) -> some View { content.toolbar(.hidden, for: .tabBar) }
    static func prepare(_ host: UIViewController) { host.hidesBottomBarWhenPushed = true }
}
struct PageLink<Destination: View, Label: View>: View {
    var body: some View { NavigationLink { destination().modifier(PushedPage()) } label: { label() } }
}
extension View {
    func pageDestination(isPresented: Binding<Bool>) -> some View { navigationDestination(isPresented: isPresented) { EmptyView() } }
}
