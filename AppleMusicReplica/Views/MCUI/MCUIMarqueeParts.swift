import SwiftUI

extension MCUI {
    // 0x1ce249388
    struct BadgeConfiguration {
        // 0x1ce2495a4
        enum Placement: Hashable {
            case appended
            case embedded
        }

        // 0x1ce249588
        struct Display {
            var badges: [MCUI.NPVM.TrailingBadge]
            var foregroundColor: Color?
            var font: Font?
            // UNREAD 0x1ce14e43c
        }

        var placement: Placement
        var display: Display
    }

    // 0x1ce249364
    struct __Key_marqueeCanExtendContentBeyondFrame: EnvironmentKey {
        static let defaultValue = true   // 0x1cdeef33c
    }
}

extension EnvironmentValues {
    var marqueeCanExtendContentBeyondFrame: Bool {
        get { self[MCUI.__Key_marqueeCanExtendContentBeyondFrame.self] }
        set { self[MCUI.__Key_marqueeCanExtendContentBeyondFrame.self] = newValue }
    }
}

#if MCUI_UNREAD
extension MCUI {
    // 0x1ce249450
    struct __Key_badge: EnvironmentKey {
        static var defaultValue: BadgeConfiguration? { unread_1ce02138c() }   // UNREAD 0x1ce02138c
    }

    // 0x1ce2493ac
    struct __Key_marqueeBoundsRestrictedEdges: EnvironmentKey {
        static var defaultValue: Set<HorizontalEdge> { unread_1cdeef354() }   // UNREAD 0x1cdeef354
    }

    // 0x1ce24942c
    struct __Key_marqueeFeathering: EnvironmentKey {
        static var defaultValue: [HorizontalEdge: CGFloat] { unread_1cdeef364() }   // UNREAD 0x1cdeef364
    }
}

extension EnvironmentValues {
    var badge: MCUI.BadgeConfiguration? {
        get { self[MCUI.__Key_badge.self] }   // 0x1cdec7324
        set { self[MCUI.__Key_badge.self] = newValue }
    }

    var marqueeBoundsRestrictedEdges: Set<HorizontalEdge> {
        get { self[MCUI.__Key_marqueeBoundsRestrictedEdges.self] }
        set { self[MCUI.__Key_marqueeBoundsRestrictedEdges.self] = newValue }
    }

    var marqueeFeathering: [HorizontalEdge: CGFloat] {
        get { self[MCUI.__Key_marqueeFeathering.self] }
        set { self[MCUI.__Key_marqueeFeathering.self] = newValue }
    }
}
#endif
