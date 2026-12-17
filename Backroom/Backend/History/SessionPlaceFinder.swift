import CoreLocation
import UIKit

@MainActor
final class SessionPlaceFinder: NSObject, CLLocationManagerDelegate, SessionPlaceDevice {
    static let shared = SessionPlaceFinder()
    private let manager = CLLocationManager()
    private let run = SessionPlaceRun()

    override private init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    private static func access(_ status: CLAuthorizationStatus) -> SessionPlaceSteps.Access {
        switch status {
        case .authorizedWhenInUse, .authorizedAlways: .allowed
        case .denied, .restricted: .refused
        default: .unknown
        }
    }

    var locationAccess: SessionPlaceSteps.Access { Self.access(manager.authorizationStatus) }
    var placesOn: Bool { ModSettings.shared.sessionPlaces }
    var open: Bool { UIApplication.shared.applicationState == .active }

    func askAccess() { manager.requestWhenInUseAuthorization() }
    func requestFix() { manager.requestLocation() }
    func stopFixes() { manager.stopUpdatingLocation() }

    func turnPlacesOff(notice: Bool) {
        ModSettings.shared.sessionPlaces = false
        if notice { Toast.show("Allow Location for Backroom in the Settings app to name sessions by place.") }
    }

    func switched(_ on: Bool) {
        run.switched(on, device: self)
    }

    func find(end: Bool, for id: UUID) {
        run.find(end: end, for: id, at: Date(), device: self)
    }

    private func located(latitude: Double, longitude: Double, at date: Date) {
        let asked = run.located(at: date, device: self)
        guard !asked.isEmpty else { return }
        Task {
            let bundled = await Work.background(.utility) { PlaceNames.nearest(latitude: latitude, longitude: longitude) }
            let geocoded = await PlaceLookupStore.shared.name(latitude: latitude, longitude: longitude)
            let name = PlaceLookup.name(geocoded: geocoded, bundled: bundled, allowed: ModSettings.shared.placeLookup)
            guard let name, ModSettings.shared.sessionPlaces else { return }
            for each in asked {
                SessionRecorder.shared.place(SessionPlace(name: name, at: date), end: each.end, for: each.id)
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let fix = locations.last else { return }
        let latitude = fix.coordinate.latitude
        let longitude = fix.coordinate.longitude
        let date = fix.timestamp
        Work.onMain { self.located(latitude: latitude, longitude: longitude, at: date) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        let raw = error as NSError
        let domain = raw.domain
        let code = raw.code
        Work.onMain {
            self.run.failed(domain: domain, code: code, device: self)
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Work.onMain {
            self.run.answered(Self.access(status), device: self)
        }
    }
}
