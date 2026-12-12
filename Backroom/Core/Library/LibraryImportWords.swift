import Foundation

extension LibraryImport {
    var failureNotice: Notice? {
        failed > 0 ? "\(failed) of \(total) item(s) could not be imported" : nil
    }

    var importedText: String {
        "Imported \(imported) audio file\(imported == 1 ? "" : "s")."
    }
}
