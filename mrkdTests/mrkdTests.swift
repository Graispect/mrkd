//
//  mrkdTests.swift
//  mrkdTests
//
//  mrkd's quiet features run on dates: a "been" mark resurfaces weeks later,
//  and a "want" gets a gentle nudge once a month. They're easy to break and
//  hard to notice when broken (nothing crashes, the memory just never comes
//  back). These tests pin the timing rules down.
//

import CoreLocation
import Foundation
import SwiftData
import Testing
@testable import mrkd

private let riyadh = (lat: 24.7136, lon: 46.6753)
private let allowedResurfaceDays: Set<Int> = [21, 23, 30, 32, 33, 37, 52, 59, 61, 73, 91, 333]

private func daysAgo(_ n: Int) -> Date {
    Calendar.current.date(byAdding: .day, value: -n, to: Date())!
}

private func monthsAgo(_ n: Int) -> Date {
    Calendar.current.date(byAdding: .month, value: -n, to: Date())!
}

// MARK: - creating marks

@Suite("creating a mark")
struct CreationTests {

    @Test("a mark keeps what you gave it")
    func storesFields() {
        let mark = Mark(type: .want, note: "see the northern lights",
                        latitude: riyadh.lat, longitude: riyadh.lon,
                        linkURL: "https://example.com", locationName: "riyadh")
        #expect(mark.type == .want)
        #expect(mark.note == "see the northern lights")
        #expect(mark.linkURL == "https://example.com")
        #expect(mark.locationName == "riyadh")
        #expect(mark.coordinate.latitude == riyadh.lat)
        #expect(mark.coordinate.longitude == riyadh.lon)
    }

    @Test("only 'been' marks are scheduled to resurface")
    func onlyBeenResurfaces() {
        let been = Mark(type: .been, note: "", latitude: 0, longitude: 0)
        #expect(been.resurfaceAfterDays != nil)
        for type in [MarkType.want, .will, .got] {
            let mark = Mark(type: type, note: "", latitude: 0, longitude: 0)
            #expect(mark.resurfaceAfterDays == nil, "\(type) should not resurface")
        }
    }

    @Test("resurface delays always come from the hand-picked list")
    func resurfaceDaysAreFromTheList() {
        for _ in 0..<200 {
            #expect(allowedResurfaceDays.contains(Mark.randomResurfaceDays()))
        }
    }

    @Test("debug fast-resurface is off, so shipped builds use real days")
    func debugFlagIsOff() {
        #expect(Mark.debugFastResurface == false)
    }
}

// MARK: - resurfacing 'been' marks

@Suite("resurfacing memories")
struct ResurfaceTests {

    @Test("the resurface date is exactly N days after the mark was made")
    func resurfaceDateMath() throws {
        let mark = Mark(type: .been, note: "", latitude: 0, longitude: 0)
        let days = try #require(mark.resurfaceAfterDays)
        let expected = Calendar.current.date(byAdding: .day, value: days, to: mark.createdAt)
        #expect(mark.resurfaceDate == expected)
    }

    @Test("a fresh memory doesn't resurface yet")
    func notYet() {
        let mark = Mark(type: .been, note: "", latitude: 0, longitude: 0)
        #expect(mark.shouldResurface == false)
    }

    @Test("an old enough memory resurfaces")
    func dueNow() throws {
        let mark = Mark(type: .been, note: "", latitude: 0, longitude: 0)
        let days = try #require(mark.resurfaceAfterDays)
        mark.createdAt = daysAgo(days + 1)
        #expect(mark.shouldResurface)
    }

    @Test("a memory resurfaces once, not every time you open the app")
    func onlyOnce() throws {
        let mark = Mark(type: .been, note: "", latitude: 0, longitude: 0)
        mark.createdAt = daysAgo(400)
        #expect(mark.shouldResurface)
        ResurfaceManager.markAsResurfaced(mark)
        #expect(mark.resurfacedAt != nil)
        #expect(mark.shouldResurface == false)
    }

    @Test("non-'been' marks never resurface, however old")
    func othersNever() {
        let want = Mark(type: .want, note: "", latitude: 0, longitude: 0)
        want.createdAt = daysAgo(1000)
        #expect(want.resurfaceDate == nil)
        #expect(want.shouldResurface == false)
    }
}

// MARK: - nudging 'want' marks

@Suite("monthly nudges")
struct NudgeTests {

    @Test("a new 'want' isn't nudged straight away")
    func notImmediately() {
        let want = Mark(type: .want, note: "", latitude: 0, longitude: 0)
        #expect(want.shouldNudge == false)
    }

    @Test("a 'want' gets nudged after a month")
    func afterAMonth() {
        let want = Mark(type: .want, note: "", latitude: 0, longitude: 0)
        want.createdAt = monthsAgo(1).addingTimeInterval(-60)
        #expect(want.shouldNudge)
    }

    @Test("accepting a nudge resets the clock")
    func acceptingResets() {
        let want = Mark(type: .want, note: "", latitude: 0, longitude: 0)
        want.createdAt = monthsAgo(3)
        #expect(want.shouldNudge)
        ResurfaceManager.nudgeAccepted(want)
        #expect(want.shouldNudge == false)
    }

    @Test("only 'want' marks are ever nudged", arguments: [MarkType.been, .will, .got])
    func onlyWants(type: MarkType) {
        let mark = Mark(type: type, note: "", latitude: 0, longitude: 0)
        mark.createdAt = monthsAgo(6)
        #expect(mark.shouldNudge == false)
    }
}

// MARK: - turning a want into a got

@MainActor
@Suite("want → got")
struct ConvertTests {

    /// A throwaway, in-memory store so tests never touch real data or iCloud.
    private func makeContext() throws -> ModelContext {
        let config = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        let container = try ModelContainer(for: Mark.self, configurations: config)
        return ModelContext(container)
    }

    @Test("getting a 'want' creates a linked 'got' at the same place")
    func convert() throws {
        let context = try makeContext()
        let want = Mark(type: .want, note: "a vintage camera",
                        latitude: riyadh.lat, longitude: riyadh.lon)
        context.insert(want)

        ResurfaceManager.convertToGot(want, note: "found it!", imageData: nil, context: context)

        let all = try context.fetch(FetchDescriptor<Mark>())
        let got = try #require(all.first { $0.originWantID == want.id })
        #expect(got.type == .got)
        #expect(got.note == "found it!")
        #expect(got.latitude == want.latitude)
        #expect(got.longitude == want.longitude)
        #expect(want.type == .got)
        #expect(want.lastNudgedAt == nil)
    }

    @Test("the nudge list only returns wants that are due")
    func nudgeQuery() throws {
        let context = try makeContext()
        let due = Mark(type: .want, note: "due", latitude: 0, longitude: 0)
        due.createdAt = monthsAgo(2)
        let fresh = Mark(type: .want, note: "fresh", latitude: 0, longitude: 0)
        let been = Mark(type: .been, note: "been", latitude: 0, longitude: 0)
        for mark in [due, fresh, been] { context.insert(mark) }

        let nudges = ResurfaceManager.getWantsToNudge(from: context)
        #expect(nudges.map(\.note) == ["due"])
    }

    @Test("the resurface list only returns memories that are due")
    func resurfaceQuery() throws {
        let context = try makeContext()
        let old = Mark(type: .been, note: "old", latitude: 0, longitude: 0)
        old.createdAt = daysAgo(400)
        let recent = Mark(type: .been, note: "recent", latitude: 0, longitude: 0)
        for mark in [old, recent] { context.insert(mark) }

        let resurfaced = ResurfaceManager.getResurfacedMarks(from: context)
        #expect(resurfaced.map(\.note) == ["old"])
    }
}
