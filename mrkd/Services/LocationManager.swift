//  LocationManager.swift
//  mrkd

import Foundation
import CoreLocation

@Observable
final class LocationManager: NSObject, CLLocationManagerDelegate {

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var lastGeocodedLocation: CLLocation?

    var currentLocation: CLLocationCoordinate2D?
    var currentLocationName: String?
    var authorizationStatus: CLAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func startUpdating() {
        manager.startUpdatingLocation()
    }

    func stopUpdating() {
        manager.stopUpdatingLocation()
    }

    static func formatPlacemark(_ placemark: CLPlacemark) -> String {
        var parts: [String] = []
        if let street = placemark.thoroughfare {
            if let number = placemark.subThoroughfare {
                parts.append("\(number) \(street)")
            } else {
                parts.append(street)
            }
        }
        if let district = placemark.subLocality {
            parts.append(district)
        }
        if let city = placemark.locality {
            parts.append(city)
        }
        if let country = placemark.country {
            parts.append(country)
        }
        if parts.isEmpty, let name = placemark.name {
            return name
        }
        return parts.joined(separator: ", ")
    }

    static func reverseGeocode(latitude: Double, longitude: Double) async -> String? {
        let geocoder = CLGeocoder()
        let location = CLLocation(latitude: latitude, longitude: longitude)
        guard let placemark = try? await geocoder.reverseGeocodeLocation(location, preferredLocale: Locale(identifier: "en_US")).first else { return nil }
        return formatPlacemark(placemark)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        currentLocation = location.coordinate

        if let last = lastGeocodedLocation, location.distance(from: last) < 50 { return }
        lastGeocodedLocation = location

        geocoder.reverseGeocodeLocation(location, preferredLocale: Locale(identifier: "en_US")) { [weak self] placemarks, _ in
            guard let placemark = placemarks?.first else { return }
            self?.currentLocationName = LocationManager.formatPlacemark(placemark)
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        if authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways {
            startUpdating()
        }
    }
}
