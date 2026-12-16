import Foundation

struct ImportModuleTurn: Equatable, Sendable {
    let order: [String]
    private(set) var out: Set<String> = []
    private(set) var tried: Set<String> = []

    init(order: [String]) {
        var seen = Set<String>()
        self.order = order.filter { seen.insert($0).inserted }
    }

    var next: String? {
        next(skipping: tried)
    }

    func next(skipping tried: Set<String>) -> String? {
        order.first { !tried.contains($0) && !out.contains($0) }
    }

    var anyLeft: Bool {
        order.contains { !out.contains($0) }
    }

    mutating func newSong() {
        tried = []
    }

    mutating func noMatch(in module: String) {
        tried.insert(module)
    }

    mutating func giveUp(on module: String) {
        out.insert(module)
    }

    static let noModules = "Importing matches each song through your streaming modules, and none is installed. Add one in Settings › Modules, then import again."

    static func stopped(names: [String]) -> String {
        let named = switch names.count {
        case 0: "Your modules"
        case 1: names[0]
        default: names.dropLast().joined(separator: ", ") + " and " + names[names.count - 1]
        }
        return "\(named) stopped answering. Check Settings › Modules, then tap Continue."
    }
}
