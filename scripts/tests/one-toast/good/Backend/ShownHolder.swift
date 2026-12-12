import SwiftUI

final class ImportState: ObservableObject {
    @Published private(set) var lastImportError: Notice?
}
