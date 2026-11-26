import Foundation

enum DiskSpace {
    static func free(at url: URL = URL(fileURLWithPath: NSHomeDirectory())) -> Int64? {
        try? url.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
            .volumeAvailableCapacityForImportantUsage
    }
}
