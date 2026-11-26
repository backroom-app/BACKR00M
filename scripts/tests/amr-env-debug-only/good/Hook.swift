import Foundation

#if DEBUG
func probe(_ docs: URL) -> Bool {
    FileManager.default.fileExists(atPath: docs.appendingPathComponent("bake-test.txt").path)
}
#endif
