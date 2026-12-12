import CoreLocation
import Foundation

let unknown = CLError(.locationUnknown) as NSError
let lasting = [CLError.Code.denied, .network, .headingFailure].map { CLError($0) as NSError }
let checks: [(holds: Bool, what: String)] = [
    (SessionPlaceSteps.Failure.locationDomain == kCLErrorDomain, "SessionPlaceSteps.Failure.locationDomain is Core Location's own error domain (kCLErrorDomain)"),
    (SessionPlaceSteps.Failure.locationUnknown == CLError.Code.locationUnknown.rawValue, "SessionPlaceSteps.Failure.locationUnknown is Core Location's own locationUnknown code"),
    (SessionPlaceSteps.Failure.of(domain: unknown.domain, code: unknown.code) == .passing, "Core Location's location unknown, read the way SessionPlaceFinder reads it (domain and code of the NSError), is a passing failure"),
] + lasting.map { (SessionPlaceSteps.Failure.of(domain: $0.domain, code: $0.code) == .lasting, "Core Location's error \($0.code) is a lasting failure") }
let failures = checks.filter { !$0.holds }
failures.forEach { print("FAIL: \($0.what)") }
exit(failures.isEmpty ? 0 : 1)
