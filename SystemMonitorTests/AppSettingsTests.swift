//
//  AppSettingsTests.swift
//  SystemMonitorTests
//
//  Created by Claude on 2026-02-07.
//

import XCTest
@testable import SystemMonitor

@MainActor
final class AppSettingsTests: XCTestCase {

    var settings: AppSettings!

    override func setUp() async throws {
        settings = AppSettings.shared
    }

    func testDefaultValues() {
        // Test default settings values
        XCTAssertEqual(settings.updateInterval, 1.0, "Default update interval should be 1.0 seconds")
        XCTAssertFalse(settings.launchAtLogin, "Launch at login should be disabled by default")
        XCTAssertFalse(settings.showInDock, "Show in dock should be disabled by default")
        XCTAssertTrue(settings.enableAlerts, "Alerts should be enabled by default")
    }

    func testUpdateIntervalRange() {
        // Test update interval bounds
        settings.updateInterval = 0.5
        XCTAssertEqual(settings.updateInterval, 0.5)

        settings.updateInterval = 5.0
        XCTAssertEqual(settings.updateInterval, 5.0)

        // Test intermediate value
        settings.updateInterval = 2.5
        XCTAssertEqual(settings.updateInterval, 2.5)
    }

    func testAlertThresholds() {
        // Test CPU alert threshold
        settings.cpuAlertThreshold = 80.0
        XCTAssertEqual(settings.cpuAlertThreshold, 80.0)

        // Test memory alert threshold
        settings.memoryAlertThreshold = 90.0
        XCTAssertEqual(settings.memoryAlertThreshold, 90.0)

        // Test temperature alert threshold
        settings.temperatureAlertThreshold = 85.0
        XCTAssertEqual(settings.temperatureAlertThreshold, 85.0)
    }

    func testResetToDefaults() {
        // Modify settings
        settings.updateInterval = 5.0
        settings.launchAtLogin = true
        settings.cpuAlertThreshold = 95.0

        // Reset to defaults
        settings.resetToDefaults()

        // Verify defaults restored
        XCTAssertEqual(settings.updateInterval, 1.0)
        XCTAssertFalse(settings.launchAtLogin)
        XCTAssertEqual(settings.cpuAlertThreshold, 80.0)
    }

    func testMenuBarSettings() {
        // Test menu bar display toggles
        settings.showCPUInMenuBar = true
        XCTAssertTrue(settings.showCPUInMenuBar)

        settings.showMemoryInMenuBar = false
        XCTAssertFalse(settings.showMemoryInMenuBar)

        settings.showNetworkInMenuBar = true
        XCTAssertTrue(settings.showNetworkInMenuBar)
    }
}
