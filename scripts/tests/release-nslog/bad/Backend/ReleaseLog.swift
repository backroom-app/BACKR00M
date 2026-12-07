import Foundation

enum ReleaseLog {
    static func report(_ copy: URL, _ error: Error) {
        NSLog("could not delete %@: %@", copy.lastPathComponent, error.localizedDescription)
    }
}
