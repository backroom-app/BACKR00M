import SwiftUI

extension View {
    func barAccessory<Accessory: View>(@ViewBuilder _ accessory: () -> Accessory) -> some View {
        overlay(alignment: .bottom) { accessory() }
    }
}
