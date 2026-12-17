//  AddMarkView.swift
//  mrkd

import SwiftUI
import SwiftData
import PhotosUI
import CoreLocation

struct PulsingBorder: ViewModifier {
    let active: Bool
    @State private var pulse = false

    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                    .stroke(MrkdTheme.blue.opacity(active ? (pulse ? 0.5 : 0.15) : 0), lineWidth: active ? 1.5 : 1)
                    .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: pulse)
            )
            .onAppear { pulse = true }
            .onChange(of: active) { _, _ in pulse = true }
    }
}

struct AddMarkView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    var convertingMark: Mark? = nil

    @State private var markType: MarkType = .been
    @State private var note = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var linkText = ""
    @State private var locationManager = LocationManager()
    @State private var showCamera = false
    @State private var showStarBurst = false
    @State private var showGotCelebration = false
    @State private var showLocationSearch = false
    @State private var manualCoordinate: CLLocationCoordinate2D?
    @State private var manualLocationName: String?
    @State private var customDate = Date()

    private var isConverting: Bool { convertingMark != nil }

    var body: some View {
        ZStack {
            MrkdTheme.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                // top bar
                HStack {
                    if isConverting {
                        Text(convertingMark?.type == .will ? "i went" : "i got it")
                            .font(MrkdTheme.vt(20))
                            .foregroundStyle(MrkdTheme.textMain)
                    }

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18))
                            .foregroundStyle(MrkdTheme.textSub)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)

                ScrollView {
                    VStack(alignment: .leading, spacing: 28) {

                        // converting info
                        if let source = convertingMark {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(source.type == .will ? "completing" : "got")
                                    .font(MrkdTheme.vt(14))
                                    .foregroundStyle(MrkdTheme.textSub)

                                Text(source.note)
                                    .font(MrkdTheme.vt(20))
                                    .foregroundStyle(colorFor(source.type))
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(MrkdTheme.buttonBG)
                            .overlay(
                                RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                                    .stroke(colorFor(source.type).opacity(0.3), lineWidth: 1)
                            )
                            .cornerRadius(MrkdTheme.radiusControl)
                        }

                        if isConverting {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("when")
                                    .font(MrkdTheme.vt(16))
                                    .foregroundStyle(MrkdTheme.textSub)

                                DatePicker("", selection: $customDate, in: ...Date(), displayedComponents: [.date])
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                    .tint(MrkdTheme.blue)
                            }
                        }

                        // type picker (only when not converting)
                        if !isConverting {
                            typePicker
                        }

                        // note
                        VStack(alignment: .leading, spacing: 8) {
                            Text("note")
                                .font(MrkdTheme.vt(16))
                                .foregroundStyle(MrkdTheme.textSub)

                            TextField("", text: $note, axis: .vertical)
                                .font(MrkdTheme.vt(20))
                                .foregroundStyle(MrkdTheme.textMain)
                                .lineLimit(1...6)
                                .padding(12)
                                .background(MrkdTheme.buttonBG)
                                .overlay(
                                    RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                                        .stroke(note.isEmpty ? MrkdTheme.hairline : MrkdTheme.blue, lineWidth: note.isEmpty ? 1 : 1.5)
                                )
                                .cornerRadius(MrkdTheme.radiusControl)
                        }

                        // image
                        VStack(alignment: .leading, spacing: 8) {
                            Text("glimpse")
                                .font(MrkdTheme.vt(16))
                                .foregroundStyle(MrkdTheme.textSub)

                            if let imageData, let uiImage = UIImage(data: imageData) {
                                ZStack(alignment: .topTrailing) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 200)
                                        .clipShape(RoundedRectangle(cornerRadius: MrkdTheme.radiusControl))

                                    Button {
                                        self.imageData = nil
                                        self.selectedPhoto = nil
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.system(size: 22))
                                            .foregroundStyle(.white.opacity(0.8))
                                            .padding(8)
                                    }
                                    .buttonStyle(.plain)
                                }
                            } else {
                                HStack(spacing: 10) {
                                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                        Text("gallery")
                                            .font(MrkdTheme.vt(18))
                                            .foregroundStyle(MrkdTheme.textSub)
                                            .frame(maxWidth: .infinity, minHeight: 44)
                                            .background(MrkdTheme.buttonBG)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                                                    .stroke(MrkdTheme.blue, lineWidth: 1.5)
                                            )
                                            .cornerRadius(MrkdTheme.radiusControl)
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        showCamera = true
                                    } label: {
                                        Text("camera")
                                            .font(MrkdTheme.vt(18))
                                            .foregroundStyle(MrkdTheme.textSub)
                                            .frame(maxWidth: .infinity, minHeight: 44)
                                            .background(MrkdTheme.buttonBG)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                                                    .stroke(MrkdTheme.blue, lineWidth: 1.5)
                                            )
                                            .cornerRadius(MrkdTheme.radiusControl)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        // link (only for wants)
                        if markType == .want && !isConverting {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("link")
                                    .font(MrkdTheme.vt(16))
                                    .foregroundStyle(MrkdTheme.textSub)

                                TextField("", text: $linkText)
                                    .font(MrkdTheme.vt(18))
                                    .foregroundStyle(MrkdTheme.textMain)
                                    .keyboardType(.URL)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .padding(12)
                                    .background(MrkdTheme.buttonBG)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                                            .stroke(MrkdTheme.hairline, lineWidth: 1)
                                    )
                                    .cornerRadius(MrkdTheme.radiusControl)
                            }
                        }

                        // location status (tap to change)
                        Button {
                            showLocationSearch = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: effectiveLocation != nil ? (manualCoordinate != nil ? "mappin.circle.fill" : "location.fill") : "location.slash")
                                    .font(.system(size: 14))
                                    .foregroundStyle(effectiveLocation != nil ? MrkdTheme.neonPink : MrkdTheme.textSub)

                                Text(effectiveLocationName ?? (effectiveLocation != nil ? "location locked" : "finding location..."))
                                    .font(MrkdTheme.vt(16))
                                    .foregroundStyle(effectiveLocation != nil ? MrkdTheme.neonPink : MrkdTheme.textSub)
                                    .multilineTextAlignment(.leading)

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12))
                                    .foregroundStyle(MrkdTheme.textSub)
                            }
                            .padding(12)
                            .background(MrkdTheme.buttonBG)
                            .overlay(
                                RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                                    .stroke(MrkdTheme.hairline, lineWidth: 1)
                            )
                            .cornerRadius(MrkdTheme.radiusControl)
                        }
                        .buttonStyle(.plain)

                        // save button
                        Button {
                            saveMark()
                        } label: {
                            Text(isConverting ? (convertingMark?.type == .will ? "mark as been" : "mark as got") : "mark it")
                                .font(MrkdTheme.vt(22))
                                .foregroundStyle(canSave ? MrkdTheme.textMain : MrkdTheme.textSub)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .frame(minHeight: 44)
                                .background(MrkdTheme.buttonBG)
                                .overlay(
                                    RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                                        .stroke(canSave ? MrkdTheme.blue : MrkdTheme.hairline, lineWidth: canSave ? 1.5 : 1)
                                )
                                .modifier(PulsingBorder(active: canSave))
                                .cornerRadius(MrkdTheme.radiusControl)
                        }
                        .buttonStyle(.plain)
                        .disabled(!canSave)
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                    .frame(maxWidth: 600)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .overlay {
            if showStarBurst {
                StarBurstView(color: colorFor(markType))
                    .allowsHitTesting(false)
            }
        }
        .fullScreenCover(isPresented: $showGotCelebration) {
            GotCelebrationView(markType: markType) {
                showGotCelebration = false
                dismiss()
            }
        }
        .onAppear {
            locationManager.requestPermission()
            locationManager.startUpdating()
            if let source = convertingMark {
                markType = source.type == .will ? .been : .got
            }
        }
        .onDisappear {
            locationManager.stopUpdating()
        }
        .onChange(of: selectedPhoto) { _, newValue in
            loadPhoto(newValue)
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraView(imageData: $imageData)
        }
        .sheet(isPresented: $showLocationSearch) {
            LocationSearchView(
                currentCoordinate: locationManager.currentLocation,
                currentName: locationManager.currentLocationName,
                onSelect: { coordinate, name in
                    manualCoordinate = coordinate
                    manualLocationName = name
                },
                onUseCurrentLocation: {
                    manualCoordinate = nil
                    manualLocationName = nil
                }
            )
            .presentationDetents([.large])
        }
    }

    private var effectiveLocation: CLLocationCoordinate2D? {
        manualCoordinate ?? locationManager.currentLocation
    }

    private var effectiveLocationName: String? {
        manualCoordinate != nil ? manualLocationName : locationManager.currentLocationName
    }

    private var canSave: Bool {
        effectiveLocation != nil && !note.isEmpty
    }

    @ViewBuilder
    private var typePicker: some View {
        HStack(spacing: 10) {
            Spacer()
            ForEach([MarkType.been, .will, .want, .got], id: \.self) { type in
                typeButton(type)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private func typeButton(_ type: MarkType) -> some View {
        Button {
            markType = type
        } label: {
            VStack(spacing: 4) {
                Image(type.rawValue)
                    .resizable()
                    .scaledToFit()
                    .frame(width: type == .want ? 37 : 34, height: type == .want ? 37 : 34)
                Text(type.rawValue)
                    .font(MrkdTheme.vt(16))
                    .foregroundStyle(markType == type ? colorFor(type) : MrkdTheme.textSub)
            }
            .frame(width: 72, height: 72)
            .background(MrkdTheme.buttonBG)
            .overlay(
                RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                    .stroke(MrkdTheme.hairline, lineWidth: 1)
            )
            .modifier(PulsingBorder(active: markType == type))
            .cornerRadius(MrkdTheme.radiusControl)
        }
        .buttonStyle(.plain)
    }

    private var activeColor: Color {
        if isConverting {
            return convertingMark?.type == .will ? MrkdTheme.beenColor : MrkdTheme.gotColor
        }
        return colorFor(markType)
    }

    private func saveMark() {
        guard let location = effectiveLocation else { return }
        let locName = effectiveLocationName

        if let source = convertingMark {
            let newType: MarkType = source.type == .will ? .been : .got
            let mark = Mark(
                type: newType,
                note: note,
                latitude: location.latitude,
                longitude: location.longitude,
                imageData: imageData,
                linkURL: nil,
                locationName: locName
            )
            mark.createdAt = customDate
            mark.originWantID = source.id
            modelContext.insert(mark)
            source.completedDate = customDate
        } else {
            let mark = Mark(
                type: markType,
                note: note,
                latitude: location.latitude,
                longitude: location.longitude,
                imageData: imageData,
                linkURL: linkText.isEmpty ? nil : linkText,
                locationName: locName
            )
            modelContext.insert(mark)
        }

        NotificationManager.scheduleResurfaceNotifications(from: modelContext)

        if markType == .been || markType == .got {
            showGotCelebration = true
        } else {
            Haptic.mark()
            showStarBurst = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                dismiss()
            }
        }
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            if let data = try? await item.loadTransferable(type: Data.self) {
                imageData = data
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
