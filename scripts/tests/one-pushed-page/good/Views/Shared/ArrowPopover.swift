extension View {
    func arrowPopoverStyle(width: CGFloat? = nil) -> some View {
        padding(8).presentationCompactAdaptation(.popover).coversBars()
    }
}
