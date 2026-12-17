//  LocationSearchView.swift
//  mrkd

import SwiftUI
import MapKit

struct LocationSearchResult: Identifiable {
    let id = UUID()
    let name: String
    let subtitle: String
    let coordinate: CLLocationCoordinate2D
    let fullAddress: String
}

struct LocationSearchView: View {

    let currentCoordinate: CLLocationCoordinate2D?
    let currentName: String?
    let onSelect: (CLLocationCoordinate2D, String) -> Void
    let onUseCurrentLocation: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var results: [LocationSearchResult] = []
    @State private var isSearching = false
    @State private var isGeocoding = false

    var body: some View {
        ZStack {
            MrkdTheme.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text("location")
                        .font(MrkdTheme.vt(20))
                        .foregroundStyle(MrkdTheme.textMain)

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
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 16)
                .padding(.top, 12)

                TextField("", text: $query, prompt: Text("search a place or address").foregroundStyle(MrkdTheme.textSub.opacity(0.5)))
                    .font(MrkdTheme.vt(18))
                    .foregroundStyle(MrkdTheme.textMain)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .padding(12)
                    .background(MrkdTheme.buttonBG)
                    .overlay(
                        RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                            .stroke(query.isEmpty ? MrkdTheme.hairline : MrkdTheme.blue, lineWidth: query.isEmpty ? 1 : 1.5)
                    )
                    .cornerRadius(MrkdTheme.radiusControl)
                    .frame(maxWidth: 600)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                Rectangle()
                    .fill(MrkdTheme.hairline)
                    .frame(height: 1)
                    .padding(.top, 16)

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if currentCoordinate != nil {
                            Button {
                                onUseCurrentLocation()
                                dismiss()
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "location.fill")
                                        .font(.system(size: 14))
                                        .foregroundStyle(MrkdTheme.neonPink)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("use current location")
                                            .font(MrkdTheme.vt(18))
                                            .foregroundStyle(MrkdTheme.neonPink)

                                        if let name = currentName {
                                            Text(name)
                                                .font(MrkdTheme.vt(14))
                                                .foregroundStyle(MrkdTheme.textSub)
                                        }
                                    }

                                    Spacer()
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            }
                            .buttonStyle(.plain)

                            Rectangle()
                                .fill(MrkdTheme.hairline)
                                .frame(height: 1)
                        }

                        if isSearching {
                            HStack {
                                Spacer()
                                Text("searching...")
                                    .font(MrkdTheme.vt(16))
                                    .foregroundStyle(MrkdTheme.textSub)
                                Spacer()
                            }
                            .padding(.top, 20)
                        }

                        ForEach(results) { result in
                            Button {
                                onSelect(result.coordinate, result.fullAddress)
                                dismiss()
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "mappin.circle.fill")
                                        .font(.system(size: 16))
                                        .foregroundStyle(MrkdTheme.blue)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(result.name)
                                            .font(MrkdTheme.vt(18))
                                            .foregroundStyle(MrkdTheme.textMain)

                                        if !result.subtitle.isEmpty {
                                            Text(result.subtitle)
                                                .font(MrkdTheme.vt(14))
                                                .foregroundStyle(MrkdTheme.textSub)
                                                .lineLimit(2)
                                        }
                                    }

                                    Spacer()
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                            }
                            .buttonStyle(.plain)

                            Rectangle()
                                .fill(MrkdTheme.hairline)
                                .frame(height: 1)
                        }

                        if query.trimmingCharacters(in: .whitespaces).count >= 2 && !isSearching {
                            Button {
                                geocodeManual(query)
                            } label: {
                                HStack(spacing: 10) {
                                    Text("꩜")
                                        .font(.system(size: 16))
                                        .foregroundStyle(MrkdTheme.neonPurple)

                                    Text(isGeocoding ? "looking up..." : "use \"\(query.trimmingCharacters(in: .whitespaces))\"")
                                        .font(MrkdTheme.vt(18))
                                        .foregroundStyle(MrkdTheme.neonPurple)
                                        .lineLimit(1)

                                    Spacer()
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            }
                            .buttonStyle(.plain)
                            .disabled(isGeocoding)

                            Rectangle()
                                .fill(MrkdTheme.hairline)
                                .frame(height: 1)
                        }
                    }
                    .frame(maxWidth: 600)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .onChange(of: query) { _, newValue in
            search(newValue)
        }
    }

    private func geocodeManual(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        isGeocoding = true

        CLGeocoder().geocodeAddressString(trimmed) { placemarks, _ in
            isGeocoding = false
            if let placemark = placemarks?.first, let location = placemark.location {
                let address = LocationManager.formatPlacemark(placemark)
                onSelect(location.coordinate, address.isEmpty ? trimmed : address)
                dismiss()
            } else {
                if let coord = currentCoordinate {
                    onSelect(coord, trimmed)
                    dismiss()
                }
            }
        }
    }

    private func search(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard trimmed.count >= 2 else {
            results = []
            return
        }

        isSearching = true

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = trimmed
        if let coord = currentCoordinate {
            request.region = MKCoordinateRegion(center: coord, latitudinalMeters: 50_000, longitudinalMeters: 50_000)
        }

        MKLocalSearch(request: request).start { response, _ in
            isSearching = false
            guard let response else {
                results = []
                return
            }

            results = response.mapItems.compactMap { item in
                guard let coordinate = item.placemark.location?.coordinate else { return nil }

                let placemark = item.placemark
                let address = LocationManager.formatPlacemark(placemark)
                let name = item.name ?? address

                return LocationSearchResult(
                    name: name,
                    subtitle: name == address ? "" : address,
                    coordinate: coordinate,
                    fullAddress: address
                )
            }
        }
    }
}
