//  mrkdWidget.swift
//  mrkdWidget

import WidgetKit
import SwiftUI
import SwiftData
import CoreText

private func registerVT323() {
    guard let url = Bundle.main.url(forResource: "VT323-Regular", withExtension: "ttf") else { return }
    CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
}

private let vt: (CGFloat) -> Font = { size in
    registerVT323()
    return .custom("VT323", size: size)
}

// MARK: - Timeline entry

struct MrkdEntry: TimelineEntry {
    let date: Date
    let totalCount: Int
    let beenCount: Int
    let willCount: Int
    let wantCount: Int
    let gotCount: Int
    let latestNote: String?
    let latestType: String?
    let willNotes: [String]
    let wantNotes: [String]
}

// MARK: - Timeline provider

struct MrkdProvider: TimelineProvider {

    func placeholder(in context: Context) -> MrkdEntry {
        MrkdEntry(
            date: .now, totalCount: 47,
            beenCount: 20, willCount: 12, wantCount: 10, gotCount: 5,
            latestNote: "coffee shop in shibuya", latestType: "been",
            willNotes: ["tokyo trip", "visit mom"], wantNotes: ["new camera"]
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (MrkdEntry) -> Void) {
        completion(fetchEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MrkdEntry>) -> Void) {
        let entry = fetchEntry()
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: .now)!
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func fetchEntry() -> MrkdEntry {
        var all: [Mark] = []

        if let groupURL = FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: "group.com.graispect.mrkd") {
            let schema = Schema([Mark.self])
            let config = ModelConfiguration(
                "mrkd", schema: schema,
                url: groupURL.appendingPathComponent("mrkd.store")
            )
            if let container = try? ModelContainer(for: schema, configurations: [config]) {
                let context = ModelContext(container)
                all = (try? context.fetch(FetchDescriptor<Mark>())) ?? []
            }
        }

        let latest = all.sorted { $0.createdAt > $1.createdAt }.first

        let wills = all.filter { $0.type == .will }.sorted { $0.createdAt > $1.createdAt }
        let wants = all.filter { $0.type == .want }.sorted { $0.createdAt > $1.createdAt }

        return MrkdEntry(
            date: .now,
            totalCount: all.count,
            beenCount: all.filter { $0.type == .been }.count,
            willCount: wills.count,
            wantCount: wants.count,
            gotCount: all.filter { $0.type == .got }.count,
            latestNote: latest?.note,
            latestType: latest?.type.rawValue,
            willNotes: Array(wills.prefix(3).map(\.note)),
            wantNotes: Array(wants.prefix(3).map(\.note))
        )
    }
}

// MARK: - Colors (widget can't access MrkdTheme from main target)

private enum W {
    static let bg = Color(red: 0.18, green: 0.18, blue: 0.18)
    static let textMain = Color(red: 0.8, green: 0.8, blue: 0.8)
    static let textSub = Color(white: 0.6)

    // text colors (what shows as the label color)
    static let beenText = Color(red: 1.0, green: 0.2, blue: 0.6)       // neonPink
    static let willText = Color(red: 0.0, green: 0.6, blue: 1.0)       // neonBlue
    static let wantText = Color(red: 0.53, green: 0.81, blue: 0.98)    // babyBlue
    static let gotText = Color(red: 0.58, green: 0.29, blue: 0.92)     // bieberPurple

    // dot/edge colors
    static let beenDot = Color(red: 0.53, green: 0.81, blue: 0.98)     // babyBlue
    static let willDot = Color(red: 0.0, green: 0.0, blue: 1.0)        // blue
    static let wantDot = Color(red: 0.0, green: 0.0, blue: 0.5)        // navy
    static let gotDot = Color(red: 0.2, green: 1.0, blue: 0.4)         // neonGreen
}

// MARK: - Lock screen: circular

struct MrkdCircularView: View {
    let entry: MrkdEntry

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 1) {
                Text("\(entry.totalCount)")
                    .font(vt(22))
                Text("mrkd")
                    .font(vt(8))
                    .opacity(0.7)
            }
        }
        .containerBackground(for: .widget) { Color.clear }
    }
}

// MARK: - Lock screen: rectangular

struct MrkdRectangularView: View {
    let entry: MrkdEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Text("mrkd")
                    .font(vt(12))
                Spacer()
                Text("\(entry.totalCount)")
                    .font(vt(12))
                    .opacity(0.7)
            }

            if let note = entry.latestNote, let type = entry.latestType {
                Text(type)
                    .font(vt(10))
                    .opacity(0.6)
                Text(note)
                    .font(vt(12))
                    .lineLimit(1)
            } else {
                Text("no marks yet")
                    .font(vt(12))
                    .opacity(0.5)
            }
        }
        .containerBackground(for: .widget) { Color.clear }
    }
}

// MARK: - Lock screen: inline

struct MrkdInlineView: View {
    let entry: MrkdEntry

    var body: some View {
        Text("mrkd · \(entry.totalCount) marks")
            .font(vt(13))
            .containerBackground(for: .widget) { Color.clear }
    }
}

// MARK: - Home screen: small

struct MrkdSmallView: View {
    let entry: MrkdEntry

    var body: some View {
        VStack(spacing: 4) {
            Text("mrkd")
                .font(vt(18))
                .foregroundStyle(W.textMain)

            Spacer()

            Text("\(entry.totalCount)")
                .font(vt(28))
                .foregroundStyle(.white)

            Spacer()

            HStack(spacing: 8) {
                typeDot(entry.beenCount, W.beenText)
                typeDot(entry.willCount, W.willText)
                typeDot(entry.wantCount, W.wantText)
                typeDot(entry.gotCount, W.gotText)
            }
        }
        .frame(maxWidth: .infinity)
        .containerBackground(for: .widget) { W.bg }
    }

    private func typeDot(_ count: Int, _ color: Color) -> some View {
        HStack(spacing: 3) {
            Circle().fill(color).frame(width: 5, height: 5)
            Text("\(count)")
                .font(vt(11))
                .foregroundStyle(W.textMain)
                .monospacedDigit()
        }
    }
}

// MARK: - Home screen: medium

struct MrkdMediumView: View {
    let entry: MrkdEntry

    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text("mrkd")
                    .font(vt(14))
                    .foregroundStyle(W.textMain)

                Text("\(entry.totalCount)")
                    .font(vt(36))
                    .foregroundStyle(.white)

                Spacer()

                VStack(alignment: .leading, spacing: 3) {
                    typeLine("been", entry.beenCount, W.beenText)
                    typeLine("will", entry.willCount, W.willText)
                    typeLine("want", entry.wantCount, W.wantText)
                    typeLine("got", entry.gotCount, W.gotText)
                }
            }

            Rectangle()
                .fill(.white.opacity(0.1))
                .frame(width: 1)

            VStack(alignment: .leading, spacing: 6) {
                Text("soon")
                    .font(vt(10))
                    .foregroundStyle(W.textSub)

                if !entry.willNotes.isEmpty {
                    Text("will")
                        .font(vt(10))
                        .foregroundStyle(W.willText)
                    ForEach(entry.willNotes, id: \.self) { note in
                        Text(note)
                            .font(vt(12))
                            .foregroundStyle(W.textMain)
                            .lineLimit(1)
                    }
                }

                if !entry.wantNotes.isEmpty {
                    Text("want")
                        .font(vt(10))
                        .foregroundStyle(W.wantText)
                    ForEach(entry.wantNotes, id: \.self) { note in
                        Text(note)
                            .font(vt(12))
                            .foregroundStyle(W.textMain)
                            .lineLimit(1)
                    }
                }

                if entry.willNotes.isEmpty && entry.wantNotes.isEmpty {
                    Text("nothing pending")
                        .font(vt(12))
                        .foregroundStyle(W.textSub)
                }

                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .containerBackground(for: .widget) { W.bg }
    }

    private func typeLine(_ label: String, _ count: Int, _ color: Color) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 5, height: 5)
            Text(label)
                .font(vt(11))
                .foregroundStyle(W.textMain)
                .frame(width: 30, alignment: .leading)
            Text("\(count)")
                .font(vt(11))
                .foregroundStyle(W.textMain)
        }
    }

    private func colorFor(_ type: String) -> Color {
        switch type {
        case "been": W.beenText
        case "will": W.willText
        case "want": W.wantText
        case "got": W.gotText
        default: W.textMain
        }
    }
}

// MARK: - Entry view router

struct MrkdWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: MrkdEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            MrkdCircularView(entry: entry)
        case .accessoryRectangular:
            MrkdRectangularView(entry: entry)
        case .accessoryInline:
            MrkdInlineView(entry: entry)
        case .systemMedium:
            MrkdMediumView(entry: entry)
        default:
            MrkdSmallView(entry: entry)
        }
    }
}

// MARK: - Widget

struct mrkdWidget: Widget {
    let kind = "com.graispect.mrkd.widget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MrkdProvider()) { entry in
            MrkdWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("mrkd")
        .description("your marks at a glance")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline,
            .systemSmall,
            .systemMedium
        ])
    }
}

#Preview(as: .systemSmall) {
    mrkdWidget()
} timeline: {
    MrkdEntry(date: .now, totalCount: 47, beenCount: 20, willCount: 12, wantCount: 10, gotCount: 5, latestNote: "coffee shop in shibuya", latestType: "been", willNotes: ["tokyo trip", "visit mom"], wantNotes: ["new camera"])
}
