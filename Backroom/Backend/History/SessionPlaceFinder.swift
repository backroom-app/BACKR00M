import CoreLocation
import UIKit

@MainActor
final class SessionPlaceFinder: NSObject, CLLocationManagerDelegate {
    static let shared = SessionPlaceFinder()
    static let endRefresh: TimeInterval = 2 * 60

    private let manager = CLLocationManager()
    private var waiting: [(id: UUID, end: Bool)] = []
    private var lastEnd: (id: UUID, at: Date)?
    private var asking = false
    private var askedBySwitch = false

    override private init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    private var allowed: Bool {
        [.authorizedWhenInUse, .authorizedAlways].contains(manager.authorizationStatus)
    }

    func turnedOn() {
        switch manager.authorizationStatus {
        case .notDetermined:
            ask(bySwitch: true)
        case .denied, .restricted:
            refused()
        default:
            break
        }
    }

    private func ask(bySwitch: Bool) {
        guard !asking else { return }
        asking = true
        askedBySwitch = bySwitch
        manager.requestWhenInUseAuthorization()
    }

    func find(end: Bool, for id: UUID) {
        guard ModSettings.shared.sessionPlaces, UIApplication.shared.applicationState == .active else { return }
        if manager.authorizationStatus == .notDetermined { ask(bySwitch: false) }
        guard allowed else { return }
        let now = Date()
        if end {
            if let last = lastEnd, last.id == id, now.timeIntervalSince(last.at) < Self.endRefresh { return }
            lastEnd = (id, now)
        }
        waiting.append((id, end))
        manager.requestLocation()
    }

    private func located(latitude: Double, longitude: Double, at date: Date) {
        let asked = waiting
        waiting = []
        guard !asked.isEmpty else { return }
        Task {
            let name = await Work.background(.utility) { PlaceNames.nearest(latitude: latitude, longitude: longitude) }
            guard let name, ModSettings.shared.sessionPlaces else { return }
            for each in asked {
                SessionRecorder.shared.place(SessionPlace(name: name, at: date), end: each.end, for: each.id)
            }
        }
    }

    private func answered(_ status: CLAuthorizationStatus) {
        guard asking, status != .notDetermined else { return }
        asking = false
        guard status == .denied || status == .restricted else { return }
        if askedBySwitch {
            refused()
        } else {
            waiting = []
            ModSettings.shared.sessionPlaces = false
        }
    }

    private func refused() {
        waiting = []
        guard ModSettings.shared.sessionPlaces else { return }
        ModSettings.shared.sessionPlaces = false
        Toast.show("Allow Location for Backroom in the Settings app to name sessions by place.")
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let fix = locations.last else { return }
        let latitude = fix.coordinate.latitude
        let longitude = fix.coordinate.longitude
        let date = fix.timestamp
        Task { @MainActor in self.located(latitude: latitude, longitude: longitude, at: date) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        Task { @MainActor in self.waiting = [] }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in self.answered(status) }
    }
}
