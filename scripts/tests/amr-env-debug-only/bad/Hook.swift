import Foundation

func probe(_ docs: URL) -> Bool {
    FileManager.default.fileExists(atPath: docs.appendingPathComponent("bake-test.txt").path)
}
