//
//  GPUMetrics.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Represents GPU performance metrics
struct GPUMetrics: Codable, Equatable {
    let usage: Double              // GPU usage percentage (0-100%)
    let deviceUtilization: Double  // Device utilization
    let rendererUtilization: Double // Renderer utilization
    let tilerUtilization: Double   // Tiler utilization (Apple Silicon)
    let allocatedMemory: UInt64    // Allocated GPU memory in bytes
    let inUseMemory: UInt64        // In-use GPU memory in bytes
    let name: String               // GPU name/model
    let isAppleSilicon: Bool       // Is Apple Silicon GPU

    /// Memory usage percentage
    var memoryUsagePercentage: Double {
        guard allocatedMemory > 0 else { return 0 }
        return Double(inUseMemory) / Double(allocatedMemory) * 100.0
    }

    /// Zero-value metrics for initialization
    static var zero: GPUMetrics {
        GPUMetrics(
            usage: 0,
            deviceUtilization: 0,
            rendererUtilization: 0,
            tilerUtilization: 0,
            allocatedMemory: 0,
            inUseMemory: 0,
            name: "Unknown GPU",
            isAppleSilicon: false
        )
    }

    /// Smart equality - only update if change is significant (>5%)
    static func == (lhs: GPUMetrics, rhs: GPUMetrics) -> Bool {
        abs(lhs.usage - rhs.usage) < 5.0 &&
        abs(lhs.deviceUtilization - rhs.deviceUtilization) < 5.0
    }
}
