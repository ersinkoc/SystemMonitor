//
//  MemoryMetrics.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Represents memory usage metrics
struct MemoryMetrics: Codable, Equatable {
    let total: UInt64           // Total physical memory in bytes
    let used: UInt64            // Total used memory in bytes
    let active: UInt64          // Active memory in bytes
    let inactive: UInt64        // Inactive memory in bytes
    let wired: UInt64           // Wired (kernel) memory in bytes
    let compressed: UInt64      // Compressed memory in bytes
    let swapUsed: UInt64        // Swap used in bytes
    let swapTotal: UInt64       // Total swap in bytes

    /// Memory pressure level
    var pressure: MemoryPressure {
        let usagePercent = Double(used) / Double(total) * 100.0
        switch usagePercent {
        case 0..<60: return .normal
        case 60..<80: return .warning
        default: return .critical
        }
    }

    /// Usage percentage (0-100)
    var usagePercentage: Double {
        guard total > 0 else { return 0 }
        return Double(used) / Double(total) * 100.0
    }

    /// Zero-value metrics for initialization
    static var zero: MemoryMetrics {
        MemoryMetrics(
            total: 0,
            used: 0,
            active: 0,
            inactive: 0,
            wired: 0,
            compressed: 0,
            swapUsed: 0,
            swapTotal: 0
        )
    }

    /// Smart equality - only update if change is significant (>50MB)
    static func == (lhs: MemoryMetrics, rhs: MemoryMetrics) -> Bool {
        let threshold: UInt64 = 50 * 1024 * 1024 // 50 MB
        return abs(Int64(lhs.used) - Int64(rhs.used)) < Int64(threshold)
    }
}

/// Memory pressure state
enum MemoryPressure: String, Codable {
    case normal     // Healthy memory usage
    case warning    // Memory getting full
    case critical   // Very high memory usage
}
