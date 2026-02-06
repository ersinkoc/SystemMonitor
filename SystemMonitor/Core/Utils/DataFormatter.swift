//
//  DataFormatter.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Formats system metric data for display
enum DataFormatter {

    /// Format bytes to human-readable string (B, KB, MB, GB, TB)
    static func formatBytes(_ bytes: Int64) -> String {
        let units = ["B", "KB", "MB", "GB", "TB"]
        var value = Double(bytes)
        var unitIndex = 0

        while value >= 1024 && unitIndex < units.count - 1 {
            value /= 1024
            unitIndex += 1
        }

        if unitIndex == 0 {
            return "\(Int(value)) \(units[unitIndex])"
        } else {
            return String(format: "%.2f %@", value, units[unitIndex])
        }
    }

    /// Format speed (bytes per second) to human-readable string
    static func formatSpeed(_ bytesPerSecond: Double) -> String {
        let units = ["B/s", "KB/s", "MB/s", "GB/s"]
        var value = bytesPerSecond
        var unitIndex = 0

        while value >= 1024 && unitIndex < units.count - 1 {
            value /= 1024
            unitIndex += 1
        }

        if unitIndex == 0 {
            return "\(Int(value)) \(units[unitIndex])"
        } else {
            return String(format: "%.2f %@", value, units[unitIndex])
        }
    }

    /// Format percentage with one decimal place
    static func formatPercentage(_ value: Double) -> String {
        return String(format: "%.1f%%", value)
    }

    /// Format temperature in Celsius
    static func formatTemperature(_ celsius: Double) -> String {
        return String(format: "%.1f°C", celsius)
    }

    /// Format frequency in MHz
    static func formatFrequency(_ mhz: Double) -> String {
        if mhz >= 1000 {
            return String(format: "%.2f GHz", mhz / 1000)
        } else {
            return String(format: "%.0f MHz", mhz)
        }
    }

    /// Format RPM (fan speed)
    static func formatRPM(_ rpm: Int) -> String {
        return "\(rpm) RPM"
    }

    /// Format power in Watts
    static func formatPower(_ watts: Double) -> String {
        return String(format: "%.2f W", watts)
    }
}
