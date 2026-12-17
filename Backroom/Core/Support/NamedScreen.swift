import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

enum NamedScreen: String, CaseIterable, Sendable {
    case terms
    case libraryEmpty = "library-empty"
    case social
    case settings
    case inbox

    var homePage: HomePage? {
        switch self {
        case .terms: nil
        case .libraryEmpty: .library
        case .social: .social
        case .settings: .library
        case .inbox: .social
        }
    }

    var pushesSettings: Bool {
        switch self {
        case .terms: false
        case .libraryEmpty: false
        case .social: false
        case .settings: true
        case .inbox: false
        }
    }

    var route: ScreenRoute {
        switch self {
        case .terms: .direct(.terms)
        case .libraryEmpty: .direct(.libraryHome)
        case .social: .direct(.social)
        case .settings: .direct(.settings)
        case .inbox: .via(start: .social, action: .openInbox, mark: .inbox)
        }
    }

    var condition: ScreenCondition {
        switch self {
        case .terms: .none
        case .libraryEmpty: .libraryEmpty
        case .social: .none
        case .settings: .none
        case .inbox: .none
        }
    }

    var expectsCover: Bool {
        switch self {
        case .terms: true
        case .libraryEmpty: false
        case .social: false
        case .settings: false
        case .inbox: false
        }
    }

    static func requested(in arguments: [String], flag: String) -> NamedScreen? {
        guard let at = arguments.firstIndex(of: flag), at + 1 < arguments.count else { return nil }
        return NamedScreen(rawValue: arguments[at + 1])
    }

    static func readyLine(name: String, top: Double, scale: Double) -> String {
        "SCREEN-READY \(name) top=\(top) scale=\(scale)"
    }

    static func failLine(name: String, reason: String, facts: String) -> String {
        "SCREEN-FAIL \(name) \(reason) \(facts)"
    }
}

enum ScreenMark: String, CaseIterable, Sendable {
    case terms, libraryHome, social, settings, inbox

    static func isShown(frame: CGRect, in bounds: CGRect) -> Bool {
        frame.contains(CGPoint(x: bounds.midX, y: bounds.midY))
    }
}

enum ScreenAction: Sendable {
    case openInbox
}

enum ScreenRoute: Sendable {
    case direct(ScreenMark)
    case via(start: ScreenMark, action: ScreenAction, mark: ScreenMark)

    var target: ScreenMark {
        switch self {
        case .direct(let mark): mark
        case .via(_, _, let mark): mark
        }
    }
}

enum ScreenCondition: Sendable {
    case none, libraryEmpty
}

struct ScreenSettle: Sendable {
    struct Tick: Sendable {
        var marks: Set<ScreenMark>
        var conditionMet: Bool
        var animating: String?
        var covered: String?
        var fingerprint: Int
        var changed: String?

        init(marks: Set<ScreenMark>, conditionMet: Bool = true, animating: String? = nil, covered: String? = nil, fingerprint: Int = 0, changed: String? = nil) {
            self.marks = marks
            self.conditionMet = conditionMet
            self.animating = animating
            self.covered = covered
            self.fingerprint = fingerprint
            self.changed = changed
        }
    }

    enum Answer: Equatable, Sendable {
        case wait
        case act(ScreenAction)
        case ready
        case fail(String)
    }

    let route: ScreenRoute
    let expectsCover: Bool
    let limit: Int
    private var ticks = 0
    private var stillTicks = 0
    private var previous: Int?
    private var acted = false
    private var finished = false
    private var startSeen = false
    private var targetSeen = false
    private var conditionSeen = false
    private var lastCovered: String?
    private var unsettled: String?

    init(route: ScreenRoute, expectsCover: Bool, limit: Int) {
        self.route = route
        self.expectsCover = expectsCover
        self.limit = limit
    }

    init(_ screen: NamedScreen) {
        self.init(route: screen.route, expectsCover: screen.expectsCover, limit: 1200)
    }

    mutating func next(_ tick: Tick) -> Answer {
        guard !finished else { return .wait }
        ticks += 1
        let fingerprintHeld = previous == tick.fingerprint
        previous = tick.fingerprint
        lastCovered = expectsCover ? nil : tick.covered
        if tick.conditionMet { conditionSeen = true }
        if case .via(let start, let action, _) = route {
            if tick.marks.contains(start) { startSeen = true }
            if !acted, tick.marks.contains(start) {
                acted = true
                stillTicks = 0
                return .act(action)
            }
        }
        let target = route.target
        if tick.marks.contains(target) { targetSeen = true }
        let coverRight = expectsCover ? tick.covered != nil : tick.covered == nil
        let ready = isActed && tick.marks.contains(target) && tick.conditionMet && coverRight
        if ready && tick.animating == nil && fingerprintHeld {
            stillTicks += 1
        } else {
            stillTicks = 0
            if let animating = tick.animating {
                unsettled = "animating \(animating)"
            } else if let changed = tick.changed {
                unsettled = "changed \(changed)"
            }
        }
        if stillTicks >= 2 {
            finished = true
            return .ready
        }
        if ticks >= limit {
            finished = true
            return .fail(failReason)
        }
        return .wait
    }

    private var isActed: Bool {
        if case .via = route { return acted }
        return true
    }

    private var failReason: String {
        if let lastCovered { return "covered by \(lastCovered)" }
        if case .via = route, !startSeen { return "start never shown" }
        if !targetSeen { return "never shown" }
        if !conditionSeen { return "condition never met" }
        guard let unsettled else { return "never still" }
        return "never still (\(unsettled))"
    }
}
