//
//  NetworkMetrics.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Represents network usage metrics
struct NetworkMetrics: Codable, Equatable {
    let bytesIn: UInt64         // Total bytes received
    let bytesOut: UInt64        // Total bytes sent
    let downloadSpeed: Double   // Current download speed in bytes/second
    let uploadSpeed: Double     // Current upload speed in bytes/second

    /// Download speed in human-readable format
    var downloadSpeedFormatted: String {
        formatSpeed(downloadSpeed)
    }

    /// Upload speed in human-readable format
    var uploadSpeedFormatted: String {
        formatSpeed(uploadSpeed)
    }

    /// Total data transferred
    var totalBytes: UInt64 {
        bytesIn + bytesOut
    }

    /// Zero-value metrics for initialization
    static var zero: NetworkMetrics {
        NetworkMetrics(
            bytesIn: 0,
            bytesOut: 0,
            downloadSpeed: 0,
            uploadSpeed: 0
        )
    }

    /// Smart equality - only update if change is significant (>100KB/s)
    static func == (lhs: NetworkMetrics, rhs: NetworkMetrics) -> Bool {
        let threshold: Double = 100 * 1024 // 100 KB/s
        return abs(lhs.downloadSpeed - rhs.downloadSpeed) < threshold &&
               abs(lhs.uploadSpeed - rhs.uploadSpeed) < threshold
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

/// Network data snapshot for historical tracking
struct NetworkSnapshot: Codable {
    let bytesIn: UInt64
    let bytesOut: UInt64
    let downloadSpeed: Double
    let uploadSpeed: Double
    let timestamp: Date
}
