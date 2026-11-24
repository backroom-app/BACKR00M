import SwiftUI
struct B: View { @State var on = false
 var body: some View { Button(on ? "Done" : "Select") {} } }
