//  Mark.swift
//  mrkd

import Foundation
import SwiftData
import CoreLocation

enum MarkType: String, Codable {
    case been
    case will
    case want
    case got
}

@Model
final class Mark: Identifiable {

    var id: UUID
    var type: MarkType
    var note: String
    var imageData: Data?
    var linkURL: String?

    var latitude: Double
    var longitude: Double
    var locationName: String?

    var createdAt: Date
    var resurfaceAfterDays: Int?
    var resurfacedAt: Date?
    var lastNudgedAt: Date?

    var originWantID: UUID?
    var completedDate: Date?

    init(
        type: MarkType,
        note: String,
        latitude: Double,
        longitude: Double,
        imageData: Data? = nil,
        linkURL: String? = nil,
        locationName: String? = nil
    ) {
        self.id = UUID()
        self.type = type
        self.note = note
        self.latitude = latitude
        self.longitude = longitude
        self.imageData = imageData
        self.linkURL = linkURL
        self.locationName = locationName
        self.createdAt = Date()

        if type == .been {
            self.resurfaceAfterDays = Mark.randomResurfaceDays()
        }
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    static let debugFastResurface = false

    var resurfaceDate: Date? {
        guard let days = resurfaceAfterDays else { return nil }
        if Mark.debugFastResurface {
            return Calendar.current.date(byAdding: .minute, value: 1, to: createdAt)
        }
        return Calendar.current.date(byAdding: .day, value: days, to: createdAt)
    }

    var shouldResurface: Bool {
        guard let date = resurfaceDate else { return false }
        return resurfacedAt == nil && Date() >= date
    }

    var shouldNudge: Bool {
        guard type == .want else { return false }
        let nudgeDate = lastNudgedAt ?? createdAt
        if Mark.debugFastResurface {
            guard let nextNudge = Calendar.current.date(byAdding: .minute, value: 2, to: nudgeDate) else { return false }
            return Date() >= nextNudge
        }
        guard let nextNudge = Calendar.current.date(byAdding: .month, value: 1, to: nudgeDate) else { return false }
        return Date() >= nextNudge
    }

    static func randomResurfaceDays() -> Int {
        [21, 23, 30, 32, 33, 37, 52, 59, 61, 73, 91, 333].randomElement() ?? 73
    }
}
