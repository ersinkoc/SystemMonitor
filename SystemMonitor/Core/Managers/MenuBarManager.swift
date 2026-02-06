//
//  MenuBarManager.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import AppKit
import SwiftUI

@MainActor
class MenuBarManager: NSObject {
    private let statusItem: NSStatusItem
    private var popover: NSPopover?
    private var eventMonitor: EventMonitor?
    private let settings = AppSettings.shared

    init(statusItem: NSStatusItem) {
        self.statusItem = statusItem
        super.init()
    }

    func setup() {
        // Configure status bar button
        if let button = statusItem.button {
            button.image = NSImage(
                systemSymbolName: "gauge.with.dots.needle.33percent",
                accessibilityDescription: "System Monitor"
            )
            button.image?.isTemplate = true
            button.action = #selector(togglePopover)
            button.target = self
        }

        // Create popover
        popover = NSPopover()
        popover?.contentSize = NSSize(width: 400, height: 600)
        popover?.behavior = .transient
        popover?.contentViewController = NSHostingController(
            rootView: PopoverContentView()
                .environmentObject(MonitoringManager.shared)
        )

        // Event monitor for clicking outside
        eventMonitor = EventMonitor(mask: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            if let popover = self?.popover, popover.isShown {
                self?.closePopover()
            }
        }
    }

    @objc func togglePopover() {
        if let popover = popover {
            if popover.isShown {
                closePopover()
            } else {
                showPopover()
            }
        }
    }

    private func showPopover() {
        guard let button = statusItem.button else { return }
        popover?.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        eventMonitor?.start()

        // Notify MonitoringManager for performance optimization
        Task { @MainActor in
            MonitoringManager.shared.setPopoverVisible(true)
        }
    }

    private func closePopover() {
        popover?.performClose(nil)
        eventMonitor?.stop()

        // Notify MonitoringManager for performance optimization
        Task { @MainActor in
            MonitoringManager.shared.setPopoverVisible(false)
        }
    }

    /// Update menu bar icon with current CPU usage
    func updateIcon(cpuUsage: Double) {
        guard let button = statusItem.button else { return }

        if settings.showCPUInMenuBar {
            let percentage = String(format: "%.0f%%", cpuUsage)
            button.title = percentage
            button.image = nil
        } else {
            button.title = ""
            button.image = NSImage(
                systemSymbolName: "gauge.with.dots.needle.33percent",
                accessibilityDescription: "System Monitor"
            )
            button.image?.isTemplate = true
        }
    }
}

// MARK: - Event Monitor

class EventMonitor {
    private var monitor: Any?
    private let mask: NSEvent.EventTypeMask
    private let handler: (NSEvent?) -> Void

    init(mask: NSEvent.EventTypeMask, handler: @escaping (NSEvent?) -> Void) {
        self.mask = mask
        self.handler = handler
    }

    deinit {
        stop()
    }

    func start() {
        guard monitor == nil else { return }
        monitor = NSEvent.addGlobalMonitorForEvents(matching: mask, handler: handler)
    }

    func stop() {
        if let monitor = monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
    }
}
