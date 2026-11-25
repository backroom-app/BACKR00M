import SwiftUI

public enum ViewingExperience: Equatable, CustomStringConvertible {
  case embedded
  case expanded
  case pip
  case fullscreen
  case detached
  public static func == (lhs: ViewingExperience, rhs: ViewingExperience) -> Bool { fatalError() }
  public var description: String { fatalError() }
}

extension ViewingExperience {
  public var isFullscreen: Bool { fatalError() }
}

public struct ViewingExperiences: OptionSet {
  public let rawValue: Int
  public init(rawValue: Int) { fatalError() }
  public static var embedded: ViewingExperiences { fatalError() }
  public static var expanded: ViewingExperiences { fatalError() }
  public static var pip: ViewingExperiences { fatalError() }
}

public struct MediaView: View {
  public init(id: String) { fatalError() }
  public var body: some View { EmptyView() }
}

public struct ViewingExperienceTransitionContext: CustomStringConvertible {
  public struct Status: Equatable {
    public static var preparing: Status { fatalError() }
    public var result: TransitionResult? { fatalError() }
    public static func == (lhs: Status, rhs: Status) -> Bool { fatalError() }
  }
  public struct TransitionResult: Equatable {
    public static var completed: TransitionResult { fatalError() }
    public static func == (lhs: TransitionResult, rhs: TransitionResult) -> Bool { fatalError() }
  }
  public var status: Status { fatalError() }
  public var fromExperience: ViewingExperience? { fatalError() }
  public var toExperience: ViewingExperience { fatalError() }
  public var description: String { fatalError() }
}

extension View {
  public func mediaAllowedViewingExperiences(_ experiences: ViewingExperiences) -> some View { self }
  public func onViewingExperienceTransition(_ action: @escaping (ViewingExperienceTransitionContext) async -> Void) -> some View { self }
}
