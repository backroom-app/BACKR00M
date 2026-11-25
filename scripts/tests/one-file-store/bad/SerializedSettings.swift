import Foundation
func persist(_ dict: [String: Any]) {
    let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("s.json")
    try? JSONSerialization.data(withJSONObject: dict).write(to: url)
}
