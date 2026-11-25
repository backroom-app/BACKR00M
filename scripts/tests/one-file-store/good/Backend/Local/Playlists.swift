import Foundation
private let file = SavedFile<[Int]>("Playlists.json", format: .json)
func persist(_ list: [Int]) { file.save(list) }
