//  ListScreen.swift
//  mrkd

import SwiftUI
import SwiftData

struct ListScreen: View {

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Mark.createdAt, order: .reverse) private var marks: [Mark]

    @State private var filter: MarkType? = nil
    @State private var convertingMark: Mark? = nil
    @State private var searchText = ""
    @State private var showSearch = false

    private var filteredMarks: [Mark] {
        var result = marks
        if let filter { result = result.filter { $0.type == filter } }
        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter {
                $0.note.lowercased().contains(q) ||
                ($0.locationName?.lowercased().contains(q) ?? false)
            }
        }
        return result
    }

    private var groupedMarks: [(String, [Mark])] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        let grouped = Dictionary(grouping: filteredMarks) { formatter.string(from: $0.createdAt) }
        return grouped.sorted { a, b in
            guard let da = filteredMarks.first(where: { formatter.string(from: $0.createdAt) == a.key })?.createdAt,
                  let db = filteredMarks.first(where: { formatter.string(from: $0.createdAt) == b.key })?.createdAt
            else { return false }
            return da > db
        }
    }

    var body: some View {
        ZStack {
            MrkdTheme.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                // header
                ZStack {
                    Text("mrkd")
                        .font(MrkdTheme.vt(28))
                        .foregroundStyle(MrkdTheme.textMain)

                    HStack {
                        Spacer()
                        Text("\(filteredMarks.count)")
                            .font(MrkdTheme.vt(21))
                            .foregroundStyle(MrkdTheme.textSub)
                            .padding(.trailing, 20)
                    }
                }
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
                .padding(.bottom, 16)

                // filter tabs + search
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        filterButton(nil, label: "all")
                        filterButton(.been, label: "been")
                        filterButton(.will, label: "will")
                        filterButton(.want, label: "want")
                        filterButton(.got, label: "got")

                        Button {
                            Haptic.tap()
                            withAnimation(.easeOut(duration: 0.2)) {
                                showSearch.toggle()
                                if !showSearch { searchText = "" }
                            }
                        } label: {
                            Image(systemName: showSearch ? "xmark" : "magnifyingglass")
                                .font(.system(size: 20))
                                .foregroundStyle(MrkdTheme.textSub)
                                .frame(width: 36, height: 36)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 12)
                }
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 8)

                // search bar
                if showSearch {
                    TextField("", text: $searchText, prompt: Text("search marks").foregroundStyle(MrkdTheme.textSub.opacity(0.5)))
                        .font(MrkdTheme.vt(18))
                        .foregroundStyle(MrkdTheme.textMain)
                        .padding(10)
                        .background(MrkdTheme.buttonBG)
                        .overlay(
                            RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                                .stroke(MrkdTheme.hairline, lineWidth: 1)
                        )
                        .cornerRadius(MrkdTheme.radiusControl)
                        .frame(maxWidth: 600)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                Rectangle()
                    .fill(MrkdTheme.hairline)
                    .frame(height: 1)

                if filteredMarks.isEmpty {
                    Spacer()
                    Text(searchText.isEmpty ? "nothing here" : "no results")
                        .font(MrkdTheme.vt(22))
                        .foregroundStyle(MrkdTheme.textSub)
                    Spacer()
                } else {
                    List {
                        ForEach(groupedMarks, id: \.0) { month, monthMarks in
                            Section {
                                ForEach(monthMarks) { mark in
                                    MarkRow(
                                        mark: mark,
                                        onConvert: { convertingMark = mark }
                                    )
                                    .frame(maxWidth: 600)
                                    .frame(maxWidth: .infinity)
                                    .listRowBackground(MrkdTheme.bg)
                                    .listRowInsets(EdgeInsets())
                                    .listRowSeparator(.hidden)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            Haptic.delete()
                                            modelContext.delete(mark)
                                        } label: {
                                            Label("delete", systemImage: "trash")
                                        }
                                    }
                                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                        if mark.type == .will && mark.completedDate == nil {
                                            Button {
                                                convertingMark = mark
                                            } label: {
                                                Label("i went", systemImage: "figure.walk")
                                            }
                                            .tint(MrkdTheme.beenColor)
                                        }
                                        if mark.type == .want && mark.completedDate == nil {
                                            Button {
                                                convertingMark = mark
                                            } label: {
                                                Label("got it", systemImage: "checkmark")
                                            }
                                            .tint(MrkdTheme.gotColor)
                                        }
                                    }
                                }
                            } header: {
                                Text(month.lowercased())
                                    .font(MrkdTheme.vt(16))
                                    .foregroundStyle(MrkdTheme.textSub)
                                    .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .refreshable {
                        Haptic.tap()
                    }
                }
            }
        }
        .fullScreenCover(item: $convertingMark) { mark in
            AddMarkView(convertingMark: mark)
        }
    }

    @ViewBuilder
    private func filterButton(_ type: MarkType?, label: String) -> some View {
        let isActive = filter == type
        let textColor: Color = {
            guard isActive, let type else { return isActive ? MrkdTheme.blue : MrkdTheme.textSub }
            return MrkdTheme.textColor(for: type)
        }()
        let edgeColor: Color = {
            guard isActive, let type else { return isActive ? MrkdTheme.blue : MrkdTheme.hairline }
            return MrkdTheme.edgeColor(for: type)
        }()

        Button {
            Haptic.tap()
            withAnimation(.easeOut(duration: 0.15)) {
                filter = type
            }
        } label: {
            HStack(spacing: 4) {
                if let type {
                    Image(type.rawValue)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                }
                Text(label)
                    .font(MrkdTheme.vt(18))
                    .foregroundStyle(textColor)
            }
            .frame(minWidth: 62, minHeight: 34)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(MrkdTheme.buttonBG)
            .overlay(
                RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                    .stroke(edgeColor, lineWidth: 1)
            )
            .cornerRadius(MrkdTheme.radiusControl)
        }
        .buttonStyle(.plain)
    }
}

struct MarkRow: View {

    let mark: Mark
    var onConvert: (() -> Void)? = nil

    @State private var expanded = false

    private var timeFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        return f
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                Haptic.tap()
                withAnimation(.easeOut(duration: 0.2)) {
                    expanded.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    typeIcon
                        .frame(width: 24, height: 24)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(mark.note)
                            .font(MrkdTheme.vt(18))
                            .foregroundStyle(MrkdTheme.textMain)
                            .lineLimit(expanded ? nil : 1)
                            .multilineTextAlignment(.leading)

                        HStack(spacing: 8) {
                            Text(mark.type.rawValue)
                                .font(MrkdTheme.vt(14))
                                .foregroundStyle(MrkdTheme.textColor(for: mark.type))

                            if let name = mark.locationName {
                                Text(name.lowercased())
                                    .font(MrkdTheme.vt(14))
                                    .foregroundStyle(MrkdTheme.textSub)
                            }

                            Spacer()

                            Text("\(mark.createdAt, style: .date) · \(timeFormatter.string(from: mark.createdAt).lowercased())")
                                .font(MrkdTheme.vt(13))
                                .foregroundStyle(MrkdTheme.textSub)
                        }

                        if let completed = mark.completedDate {
                            Text(mark.type == .will ? "been there on \(completed, style: .date)" : "got that on \(completed, style: .date)")
                                .font(MrkdTheme.vt(14))
                                .foregroundStyle(MrkdTheme.neonPurple)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
            }
            .buttonStyle(.plain)

            if expanded {
                VStack(alignment: .leading, spacing: 10) {
                    if let data = mark.imageData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 200)
                            .clipped()
                            .cornerRadius(MrkdTheme.radiusControl)
                    }

                    if let link = mark.linkURL, !link.isEmpty, let url = URL(string: link) {
                        Link(destination: url) {
                            HStack(spacing: 6) {
                                Image(systemName: "link")
                                    .font(.system(size: 12))
                                Text(link)
                                    .lineLimit(1)
                            }
                            .font(MrkdTheme.vt(14))
                            .foregroundStyle(MrkdTheme.neonBlue)
                        }
                    }

                    // action buttons
                    HStack(spacing: 10) {
                        if mark.type == .will && mark.completedDate == nil {
                            Button {
                                onConvert?()
                            } label: {
                                Text("i went")
                                    .font(MrkdTheme.vt(16))
                                    .foregroundStyle(MrkdTheme.beenColor)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(MrkdTheme.buttonBG)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                                            .stroke(MrkdTheme.beenColor.opacity(0.4), lineWidth: 1)
                                    )
                                    .cornerRadius(MrkdTheme.radiusControl)
                            }
                            .buttonStyle(.plain)
                        }

                        if mark.type == .want && mark.completedDate == nil {
                            Button {
                                onConvert?()
                            } label: {
                                Text("got it")
                                    .font(MrkdTheme.vt(16))
                                    .foregroundStyle(MrkdTheme.gotColor)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(MrkdTheme.buttonBG)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                                            .stroke(MrkdTheme.gotColor.opacity(0.4), lineWidth: 1)
                                    )
                                    .cornerRadius(MrkdTheme.radiusControl)
                            }
                            .buttonStyle(.plain)
                        }

                        Spacer()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
            }

            Rectangle()
                .fill(MrkdTheme.hairline)
                .frame(height: 1)
        }
    }

    @ViewBuilder
    private var typeIcon: some View {
        switch mark.type {
        case .been:
            Image("been")
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
        case .will:
            Image("will")
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
        case .want:
            Image("want")
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
        case .got:
            Image("got")
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
        }
    }
}
