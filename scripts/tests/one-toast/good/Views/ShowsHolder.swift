import SwiftUI

struct ImportNotices: View {
    @ObservedObject var state: ImportState

    var body: some View {
        Color.clear.toast($state.lastImportError)
    }
}
