public enum ViewingExperience: Equatable, CustomStringConvertible {
  case embedded
  case expanded
  case pip
  case fullscreen
  case detached
  public static func == (lhs: ViewingExperience, rhs: ViewingExperience) -> Bool { fatalError() }
  public var description: String { fatalError() }
}
