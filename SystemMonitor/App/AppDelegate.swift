//
//  AppDelegate.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import AppKit
import SwiftUI
import os.log

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var menuBarManager: MenuBarManager?
    private var iconUpdateTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide from Dock - Agent app style
        NSApp.setActivationPolicy(.accessory)

        // Create status bar item
        statusItem = NSStatusBar.system.statusItem(
            withLength: NSStatusItem.variableLength
        )

        guard let statusItem = statusItem else {
            AppLogger.fault("Failed to create status item", category: AppLogger.general)
            return
        }

        // Setup menu bar manager
        menuBarManager = MenuBarManager(statusItem: statusItem)
        menuBarManager?.setup()

        // Start monitoring
        Task { @MainActor in
            MonitoringManager.shared.startMonitoring()
        }

        // Update menu bar icon periodically
        iconUpdateTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                if let cpuUsage = MonitoringManager.shared.currentMetrics?.cpu.usage {
                    self?.menuBarManager?.updateIcon(cpuUsage: cpuUsage)
                }
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Stop icon updates
        iconUpdateTimer?.invalidate()

        // Restore all fans to automatic mode (safety)
        Task {
            let fanController = FanController()
            await fanController.restoreAllToAutomatic()
        }

        // Stop monitoring
        Task { @MainActor in
            MonitoringManager.shared.stopMonitoring()
        }
    }
}
