import SwiftUI

struct AccountScreen: View {
    let email: String?

    var body: some View {
        Text("Create")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    TopBarMenu(systemName: "person.crop.circle", label: "Account") {
                        if let email { Text(email) }
                        Button("Sign Out", menuIcon: "rectangle.portrait.and.arrow.right") {}
                    }
                }
            }
    }
}
