import SwiftUI

extension View {
    func listRowSides() -> some View {
        listRowInsets(EdgeInsets(top: .zero, leading: Design.List.rowSide,
                                 bottom: .zero, trailing: Design.List.rowSide))
    }

    func listRowPadded() -> some View {
        listRowInsets(EdgeInsets(top: Design.List.rowVertical, leading: Design.List.rowSide,
                                 bottom: Design.List.rowVertical, trailing: Design.List.rowSide))
    }
}
