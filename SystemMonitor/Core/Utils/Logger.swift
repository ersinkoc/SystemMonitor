//
//  Logger.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-07.
//

import Foundation
import os.log

/// Centralized logging utility for SystemMonitor
enum AppLogger {

    private static let subsystem = "com.systemmonitor.app"

    /// General app logs
    static let general = OSLog(subsystem: subsystem, category: "general")

    /// Monitoring-related logs
    static let monitoring = OSLog(subsystem: subsystem, category: "monitoring")

    /// Notification logs
    static let notifications = OSLog(subsystem: subsystem, category: "notifications")

    /// Export/IO logs
    static let export = OSLog(subsystem: subsystem, category: "export")

    /// Error logs
    static let error = OSLog(subsystem: subsystem, category: "error")

    // MARK: - Convenience Methods

    static func log(_ message: String, category: OSLog = AppLogger.general, type: OSLogType = .info) {
        os_log("%{public}@", log: category, type: type, message)
    }

    static func debug(_ message: String, category: OSLog = AppLogger.general) {
        os_log("%{public}@", log: category, type: .debug, message)
    }

    static func info(_ message: String, category: OSLog = AppLogger.general) {
        os_log("%{public}@", log: category, type: .info, message)
    }

    static func error(_ message: String, category: OSLog = AppLogger.error) {
        os_log("%{public}@", log: category, type: .error, message)
    }

    static func fault(_ message: String, category: OSLog = AppLogger.error) {
        os_log("%{public}@", log: category, type: .fault, message)
    }
}
