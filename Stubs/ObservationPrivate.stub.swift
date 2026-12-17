import Observation

// The iOS 27 SDK declares ObservationTracking and withObservationTracking(options:) itself, marked
// iOS 27; iOS 26 already ships the same symbols. This wrapper is emitted into the caller, so the call
// links (weakly) to Observation's own symbol; gen.sh builds and marks this interface with
// -disable-availability-checking so the iOS 26 deployment target accepts it.
@available(iOS 26.0, macOS 26.0, *)
@_alwaysEmitIntoClient
public func withDidSetObservationTracking<T>(_ apply: () -> T, onChange: @escaping @Sendable () -> Void) -> T {
  withObservationTracking(options: .didSet, apply, onChange: { _ in onChange() })
}
