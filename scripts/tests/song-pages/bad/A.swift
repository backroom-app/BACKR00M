import SwiftUI
struct A: View { var body: some View { ScrollView(.horizontal) { Text("x") }.scrollTargetBehavior(.paging) } }
