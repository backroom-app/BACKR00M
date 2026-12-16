final class BarCover {
    func hold() -> Hold { Hold() }
}
extension View {
    func coversBars() -> some View { modifier(CoversBars()) }
}
