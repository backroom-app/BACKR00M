import SwiftUI

enum Padding {
    static let rowSide: CGFloat = 20
    static let rowVertical: CGFloat = 8
    static let rowArt: CGFloat = 48
    static let artToText: CGFloat = 12
    static let screenTop: CGFloat = 8
    static let screenBottom: CGFloat = 60
}

extension View {
    func listRowSides() -> some View {
        listRowInsets(EdgeInsets(top: 0, leading: Padding.rowSide, bottom: 0, trailing: Padding.rowSide))
    }

    func listRowPadded() -> some View {
        listRowInsets(EdgeInsets(top: Padding.rowVertical, leading: Padding.rowSide,
                                 bottom: Padding.rowVertical, trailing: Padding.rowSide))
    }
}
