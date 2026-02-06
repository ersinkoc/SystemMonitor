//
//  DiskMetrics.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Represents disk usage metrics
struct DiskMetrics: Codable, Equatable {
    let totalSpace: UInt64         // Total disk space in bytes
    let freeSpace: UInt64          // Free disk space in bytes
    let usedSpace: UInt64          // Used disk space in bytes
    let readBytes: UInt64          // Total bytes read
    let writeBytes: UInt64         // Total bytes written
    let readSpeed: Double          // Current read speed in bytes/second
    let writeSpeed: Double         // Current write speed in bytes/second
    let mountPoint: String         // Mount point (e.g., "/")

    /// Usage percentage (0-100)
    var usagePercentage: Double {
        guard totalSpace > 0 else { return 0 }
        return Double(usedSpace) / Double(totalSpace) * 100.0
    }

    /// Free space percentage
    var freePercentage: Double {
        guard totalSpace > 0 else { return 0 }
        return Double(freeSpace) / Double(totalSpace) * 100.0
    }

    /// Read speed formatted
    var readSpeedFormatted: String {
        formatSpeed(readSpeed)
    }

    /// Write speed formatted
    var writeSpeedFormatted: String {
        formatSpeed(writeSpeed)
    }

    /// Zero-value metrics for initialization
    static var zero: DiskMetrics {
        DiskMetrics(
            totalSpace: 0,
            freeSpace: 0,
            usedSpace: 0,
            readBytes: 0,
            writeBytes: 0,
            readSpeed: 0,
            writeSpeed: 0,
            mountPoint: "/"
        )
    }

    /// Smart equality - only update if change is significant (>100MB or >1MB/s)
    static func == (lhs: DiskMetrics, rhs: DiskMetrics) -> Bool {
        let spaceThreshold: UInt64 = 100 * 1024 * 1024 // 100 MB
        let speedThreshold: Double = 1024 * 1024 // 1 MB/s

        return abs(Int64(lhs.usedSpace) - Int64(rhs.usedSpace)) < Int64(spaceThreshold) &&
               abs(lhs.readSpeed - rhs.readSpeed) < speedThreshold &&
               abs(lhs.writeSpeed - rhs.writeSpeed) < speedThreshold
    }

    // MARK: - Private Helpers

    private func formatSpeed(_ bytesPerSecond: Double) -> String {
        let kb = bytesPerSecond / 1024
        let mb = kb / 1024
        let gb = mb / 1024

        if gb >= 1 {
            return String(format: "%.2f GB/s", gb)
        } else if mb >= 1 {
            return String(format: "%.2f MB/s", mb)
        } else if kb >= 1 {
            return String(format: "%.2f KB/s", kb)
        } else {
            return String(format: "%.0f B/s", bytesPerSecond)
        }
    }
}
