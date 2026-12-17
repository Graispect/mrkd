//  MainView.swift
//  mrkd

import SwiftUI
import SwiftData

enum Tab {
    case map
    case list
}

struct MainView: View {

    @Environment(\.modelContext) private var modelContext

    @State private var selectedTab: Tab = .map
    @State private var showingAddSheet = false
    @State private var showingResurface = false
    @State private var resurfacedMarks: [Mark] = []
    @State private var nudgeMarks: [Mark] = []
    @State private var hasCheckedResurface = false

    private let TAB_BAR_HEIGHT: CGFloat = 64

    var body: some View {
        ZStack(alignment: .bottom) {

            if selectedTab == .map {
                MapScreen(onMarkHere: { showingAddSheet = true })
                    .ignoresSafeArea()
            } else {
                ListScreen()
            }

            // tab bar
            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color(red: 0.28, green: 0.28, blue: 0.28))
                    .shadow(color: .black.opacity(0.4), radius: 10, y: -2)
                    .frame(height: TAB_BAR_HEIGHT)

                HStack(alignment: .center, spacing: 0) {

                    Button {
                        selectedTab = .map
                    } label: {
                        Image("mapicon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 35, height: 35)
                            .opacity(selectedTab == .map ? 1 : 0.5)
                            .frame(width: 48, height: 48)
                            .contentShape(Rectangle())
                    }
                    .frame(maxWidth: .infinity)

                    Button {
                        showingAddSheet = true
                    } label: {
                        Image("addicon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 44, height: 44)
                            .saturation(1000)
                            .brightness(7)
                    }
                    .frame(maxWidth: .infinity)

                    Button {
                        selectedTab = .list
                    } label: {
                        Image("listicon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 38, height: 38)
                            .saturation(1.1)
                            .opacity(selectedTab == .list ? 1 : 0.5)
                            .frame(width: 48, height: 48)
                            .contentShape(Rectangle())
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
            }
            .frame(maxWidth: 500)
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .fullScreenCover(isPresented: $showingAddSheet) {
            AddMarkView()
        }
        .overlay {
            if showingResurface {
                ResurfaceOverlay(
                    resurfaced: resurfacedMarks,
                    nudges: nudgeMarks,
                    onDismiss: { showingResurface = false }
                )
                .transition(.opacity)
            }
        }
        .onAppear {
            checkResurfaces()
        }
    }

    private func checkResurfaces() {
        guard !hasCheckedResurface else { return }
        hasCheckedResurface = true

        resurfacedMarks = ResurfaceManager.getResurfacedMarks(from: modelContext)
        nudgeMarks = ResurfaceManager.getWantsToNudge(from: modelContext)

        if !resurfacedMarks.isEmpty || !nudgeMarks.isEmpty {
            showingResurface = true
        }
    }
}
