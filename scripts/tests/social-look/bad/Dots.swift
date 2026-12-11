import SwiftUI

struct Dots: View {
    let name: String
    var body: some View { Text(name).lineLimit(1) }
}
