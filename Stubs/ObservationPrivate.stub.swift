import Observation

@available(iOS 26.0, macOS 26.0, *)
@_originallyDefinedIn(module: "Observation", iOS 26.0, macOS 26.0)
public struct ObservationTracking {
  public struct Options: SetAlgebra, Equatable, ExpressibleByArrayLiteral, Sendable {
    public typealias Element = Options
    public typealias ArrayLiteralElement = Options
    public init() { fatalError() }
    public init(arrayLiteral elements: Options...) { fatalError() }
    public static var willSet: Options { fatalError() }
    public static var didSet: Options { fatalError() }
    public static var `deinit`: Options { fatalError() }
    public static func == (lhs: Options, rhs: Options) -> Bool { fatalError() }
    public func union(_ other: Options) -> Options { fatalError() }
    public func intersection(_ other: Options) -> Options { fatalError() }
    public func symmetricDifference(_ other: Options) -> Options { fatalError() }
    public func contains(_ member: Options) -> Bool { fatalError() }
    public mutating func insert(_ newMember: Options) -> (inserted: Bool, memberAfterInsert: Options) { fatalError() }
    public mutating func remove(_ member: Options) -> Options? { fatalError() }
    public mutating func update(with newMember: Options) -> Options? { fatalError() }
    public mutating func formUnion(_ other: Options) { fatalError() }
    public mutating func formIntersection(_ other: Options) { fatalError() }
    public mutating func formSymmetricDifference(_ other: Options) { fatalError() }
  }

  public struct Event {
    public struct Kind: Equatable, Sendable {
      public static var initial: Kind { fatalError() }
      public static var willSet: Kind { fatalError() }
      public static var didSet: Kind { fatalError() }
      public static var `deinit`: Kind { fatalError() }
      public static func == (lhs: Kind, rhs: Kind) -> Bool { fatalError() }
    }
    public var kind: Kind { fatalError() }
    public func matches<Subject: Observable>(_ keyPath: PartialKeyPath<Subject>) -> Bool { fatalError() }
    public func cancel() { fatalError() }
  }

  public struct Token: ~Copyable {
    deinit {}
    public func cancel() { fatalError() }
  }
}

@available(iOS 26.0, macOS 26.0, *)
@_originallyDefinedIn(module: "Observation", iOS 26.0, macOS 26.0)
public func withObservationTracking<T: ~Copyable, E: Error>(options: ObservationTracking.Options, _ apply: () throws(E) -> T, onChange: @escaping @Sendable (ObservationTracking.Event) -> Void) throws(E) -> T { fatalError() }

@available(iOS 26.0, macOS 26.0, *)
@_originallyDefinedIn(module: "Observation", iOS 26.0, macOS 26.0)
public func withContinuousObservation(options: ObservationTracking.Options, apply: @escaping @isolated(any) @Sendable (ObservationTracking.Event) -> Void) -> ObservationTracking.Token { fatalError() }
