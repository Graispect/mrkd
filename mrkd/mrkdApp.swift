//  mrkdApp.swift
//  mrkd
//  Created by M K on 27/06/2026.

import SwiftUI
import SwiftData
import CoreText
import WidgetKit
import UIKit

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        UIDevice.current.userInterfaceIdiom == .pad ? .all : .portrait
    }
}

private let sharedModelContainer: ModelContainer = {
    let schema = Schema([Mark.self])
    if let groupURL = FileManager.default
        .containerURL(forSecurityApplicationGroupIdentifier: "group.com.graispect.mrkd") {
        let config = ModelConfiguration(
            "mrkd",
            schema: schema,
            url: groupURL.appendingPathComponent("mrkd.store"),
            cloudKitDatabase: .automatic
        )
        return try! ModelContainer(for: schema, configurations: [config])
    }
    let config = ModelConfiguration(schema: schema, cloudKitDatabase: .automatic)
    return try! ModelContainer(for: schema, configurations: [config])
}()

@main
struct mrkdApp: App {

    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    init() {
        registerFont()
        NotificationManager.requestPermission()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                    WidgetCenter.shared.reloadAllTimelines()
                }
        }
        .modelContainer(sharedModelContainer)
    }

    private func registerFont() {
        guard let url = Bundle.main.url(forResource: "VT323-Regular", withExtension: "ttf") else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
}
