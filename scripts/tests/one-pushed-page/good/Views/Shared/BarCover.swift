final class BarCover {
    func hold() -> Hold { Hold() }
    func settle() { tabs?.popupBar.alpha = covered ? 0.01 : 1 }
}
extension View {
    func coversBars() -> some View { modifier(CoversBars()) }
}
