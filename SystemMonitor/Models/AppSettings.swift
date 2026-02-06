//
//  AppSettings.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation
import SwiftUI

/// Application settings with @AppStorage persistence
@MainActor
class AppSettings: ObservableObject {
    static let shared = AppSettings()

    // MARK: - General Settings

    @AppStorage("updateInterval") var updateInterval: Double = 1.0
    @AppStorage("launchAtLogin") var launchAtLogin: Bool = false
    @AppStorage("showInDock") var showInDock: Bool = false

    // MARK: - Menu Bar Settings

    @AppStorage("showCPUInMenuBar") var showCPUInMenuBar: Bool = true
    @AppStorage("showMemoryInMenuBar") var showMemoryInMenuBar: Bool = false
    @AppStorage("showNetworkInMenuBar") var showNetworkInMenuBar: Bool = false
    @AppStorage("menuBarIconStyle") var menuBarIconStyle: String = "percentage"

    // MARK: - Alert Settings

    @AppStorage("enableAlerts") var enableAlerts: Bool = false
    @AppStorage("cpuAlertThreshold") var cpuAlertThreshold: Double = 80.0
    @AppStorage("memoryAlertThreshold") var memoryAlertThreshold: Double = 90.0
    @AppStorage("temperatureAlertThreshold") var temperatureAlertThreshold: Double = 85.0

    // MARK: - Appearance Settings

    @AppStorage("colorScheme") var colorScheme: String = "system" // system, light, dark

    private init() {}

    /// Reset all settings to defaults
    func resetToDefaults() {
        updateInterval = 1.0
        launchAtLogin = false
        showInDock = false
        showCPUInMenuBar = true
        showMemoryInMenuBar = false
        showNetworkInMenuBar = false
        menuBarIconStyle = "percentage"
        enableAlerts = false
        cpuAlertThreshold = 80.0
        memoryAlertThreshold = 90.0
        temperatureAlertThreshold = 85.0
        colorScheme = "system"
    }
}
