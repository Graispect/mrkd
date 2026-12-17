//  MapScreen.swift
//  mrkd

import SwiftUI
import MapKit
import SwiftData

struct MapScreen: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var marks: [Mark]
    @State private var selectedMark: Mark?
    @State private var camera: MapCameraPosition = .userLocation(fallback: .automatic)
    var onMarkHere: (() -> Void)? = nil

    private func trail(for type: MarkType) -> [CLLocationCoordinate2D] {
        marks.filter { $0.type == type }
            .sorted { $0.createdAt < $1.createdAt }
            .map { $0.coordinate }
    }

    private func trailColor(for type: MarkType) -> Color {
        switch type {
        case .been: MrkdTheme.blue
        case .will: MrkdTheme.neonPink
        case .got:  MrkdTheme.blue
        case .want: MrkdTheme.neonPurple
        }
    }

    @MapContentBuilder
    private func trailOverlay(for type: MarkType) -> some MapContent {
        let coords = trail(for: type)
        if coords.count >= 2 {
            MapPolyline(coordinates: coords)
                .stroke(trailColor(for: type).opacity(0.73), style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
        }
    }

    var body: some View {
        ZStack {
            Map(position: $camera, selection: $selectedMark) {
                UserAnnotation()

                trailOverlay(for: .been)
                trailOverlay(for: .will)
                trailOverlay(for: .want)
                trailOverlay(for: .got)

                ForEach(marks) { mark in
                    Annotation("", coordinate: mark.coordinate, anchor: .center) {
                        MarkPin(mark: mark)
                    }
                    .tag(mark)
                }
            }
            .mapStyle(.standard(elevation: .flat, emphasis: .muted, pointsOfInterest: .excludingAll, showsTraffic: false))
            .colorScheme(.dark)
            .mapControls {}
            .overlay {
                Color.black.opacity(0.25)
                    .allowsHitTesting(false)
                    .ignoresSafeArea()
            }

            // empty state
            if marks.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 32))
                        .foregroundStyle(MrkdTheme.textSub)
                    Text("mark something")
                        .font(MrkdTheme.vt(22))
                        .foregroundStyle(MrkdTheme.textSub .opacity(0.7))
                    Text("or everything.\n\n\n")
                        .font(MrkdTheme.vt(14))
                        .foregroundStyle(MrkdTheme.textSub.opacity(0.7))
                }
            }




            // selected mark card
            if let mark = selectedMark {
                VStack {
                    Spacer()
                    MarkCard(mark: mark, onDismiss: {
                        Haptic.tap()
                        selectedMark = nil
                    })
                    .frame(maxWidth: 500)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.easeOut(duration: 0.25), value: selectedMark)
            }
        }
        .onChange(of: selectedMark) { old, new in
            if new != nil { Haptic.pin() }
        }


    }
}

struct MarkPin: View {

    let mark: Mark
    @State private var glowScale: CGFloat = 1.0
    @State private var glowOpacity: Double = 0.6

    var body: some View {
        ZStack {
            Circle()
                .fill(colorFor(mark.type).opacity(glowOpacity * 0.3))
                .frame(width: 28, height: 28)
                .scaleEffect(glowScale)

            if mark.type == .want || mark.type == .got {
                Image(systemName: mark.type == .got ? "diamond.fill" : "diamond")
                    .font(.system(size: 12))
                    .foregroundStyle(colorFor(mark.type))
            } else {
                Circle()
                    .fill(mark.type == .will ? Color.clear : colorFor(mark.type).opacity(0.8))
                    .stroke(colorFor(mark.type), lineWidth: mark.type == .will ? 2 : 0)
                    .frame(width: 14, height: 14)
            }
        }
        .shadow(color: colorFor(mark.type).opacity(0.6), radius: 6)
        .onAppear {
            let speed: Double = mark.type == .will ? 1.8 : 2.5
            withAnimation(.easeInOut(duration: speed).repeatForever(autoreverses: true)) {
                glowScale = mark.type == .will ? 1.4 : 1.6
                glowOpacity = mark.type == .will ? 0.2 : 0.8
            }
        }
    }

    private func colorFor(_ type: MarkType) -> Color {
        switch type {
        case .been: MrkdTheme.beenColor
        case .will: MrkdTheme.willColor
        case .want: MrkdTheme.wantColor
        case .got:  MrkdTheme.gotColor
        }
    }
}

struct MarkCard: View {

    let mark: Mark
    var onDismiss: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // hero image
            if let data = mark.imageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 180)
                    .clipped()
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(mark.type.rawValue)
                        .font(MrkdTheme.vt(18))
                        .foregroundStyle(MrkdTheme.textColor(for: mark.type))

                    Spacer()

                    Text(mark.createdAt, style: .date)
                        .font(MrkdTheme.vt(14))
                        .foregroundStyle(MrkdTheme.textSub)

                    Button {
                        onDismiss?()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12))
                            .foregroundStyle(MrkdTheme.textSub)
                            .frame(width: 28, height: 28)
                    }
                    .buttonStyle(.plain)
                }

                Text(mark.note)
                    .font(MrkdTheme.vt(20))
                    .foregroundStyle(MrkdTheme.textMain)
                    .lineLimit(3)

                if let name = mark.locationName {
                    Text(name.lowercased())
                        .font(MrkdTheme.vt(14))
                        .foregroundStyle(MrkdTheme.lightGray)
                }
            }
            .padding(16)
        }
        .background(MrkdTheme.cardDark)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(MrkdTheme.hairline, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.5), radius: 12, y: 4)
        .onTapGesture { onDismiss?() }
    }
}
