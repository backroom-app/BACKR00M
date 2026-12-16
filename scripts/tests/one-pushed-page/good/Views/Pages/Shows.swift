struct Shows: View {
    var body: some View {
        Text("a")
            .sheet(isPresented: $a) { Inner().fittedSheetHeights() }
            .popover(isPresented: $b) { Text("b").arrowPopoverStyle() }
            .fullScreenCover(isPresented: $c) { Text("c").coversBars() }
            .sheet(item: $d) { Panel(item: $0) }
    }
}
struct Panel: View {
    var body: some View { Text("d").panelSheetHeights() }
}
func share() {
    let hold = BarCover.shared.hold()
    sheet.completionWithItemsHandler = { _, _, _, _ in hold.release() }
    top.present(sheet, animated: true)
}
func video() {
    screen.modalPresentationStyle = .fullScreen
    top.present(screen, animated: true)
}
func ask() {
    top.present(alert, animated: true)
}
