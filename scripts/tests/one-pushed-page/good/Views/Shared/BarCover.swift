final class BarCover {
    func hold() -> Hold { Hold() }
    func settle() { tabs?.setTabBarHidden(true, animated: true) }
}
extension View {
    func coversBars() -> some View { modifier(CoversBars()) }
}
