//  ResurfaceManager.swift
//  mrkd

import Foundation
import SwiftData

struct ResurfaceManager {

    static func getResurfacedMarks(from context: ModelContext) -> [Mark] {
        let descriptor = FetchDescriptor<Mark>()
        guard let all = try? context.fetch(descriptor) else { return [] }
        return all.filter { $0.shouldResurface }
    }

    static func getWantsToNudge(from context: ModelContext) -> [Mark] {
        let descriptor = FetchDescriptor<Mark>()
        guard let all = try? context.fetch(descriptor) else { return [] }
        return all.filter { $0.shouldNudge }
    }

    static func markAsResurfaced(_ mark: Mark) {
        mark.resurfacedAt = Date()
    }

    static func nudgeAccepted(_ mark: Mark) {
        mark.lastNudgedAt = Date()
    }

    static func convertToGot(_ want: Mark, note: String, imageData: Data?, context: ModelContext) {
        want.type = .got
        want.lastNudgedAt = nil

        let gotMark = Mark(
            type: .got,
            note: note,
            latitude: want.latitude,
            longitude: want.longitude,
            imageData: imageData
        )
        gotMark.originWantID = want.id

        context.insert(gotMark)
    }
}
