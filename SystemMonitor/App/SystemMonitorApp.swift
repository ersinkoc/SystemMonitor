//
//  SystemMonitorApp.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

@main
struct SystemMonitorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Settings scene (will be implemented in Phase 5)
        Settings {
            Text("Settings - Coming Soon")
                .frame(width: 500, height: 400)
        }
    }
}
