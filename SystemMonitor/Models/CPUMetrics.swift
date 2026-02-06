//
//  CPUMetrics.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Represents CPU performance metrics
struct CPUMetrics: Codable, Equatable {
    let usage: Double              // Overall CPU usage (0-100%)
    let perCoreUsage: [Double]     // Per-core usage
    let frequency: Double          // CPU frequency in MHz
    let temperature: Double?       // CPU temperature in Celsius (optional)
    let userTime: Double           // User time percentage
    let systemTime: Double         // System time percentage
    let idleTime: Double           // Idle time percentage
    let thermalState: ThermalState // Thermal throttling state

    /// Zero-value metrics for initialization
    static var zero: CPUMetrics {
        CPUMetrics(
            usage: 0,
            perCoreUsage: [],
            frequency: 0,
            temperature: nil,
            userTime: 0,
            systemTime: 0,
            idleTime: 100,
            thermalState: .nominal
        )
    }

    /// Smart equality - only update if change is significant (>1%)
    static func == (lhs: CPUMetrics, rhs: CPUMetrics) -> Bool {
        abs(lhs.usage - rhs.usage) < 1.0 &&
        abs(lhs.userTime - rhs.userTime) < 1.0 &&
        abs(lhs.systemTime - rhs.systemTime) < 1.0
    }
}

/// Thermal state of the system
enum ThermalState: String, Codable {
    case nominal    // Normal operating temperature
    case fair       // Slightly elevated
    case serious    // High temperature
    case critical   // Thermal throttling active

    /// Convert from ProcessInfo.ThermalState
    init(from state: ProcessInfo.ThermalState) {
        switch state {
        case .nominal: self = .nominal
        case .fair: self = .fair
        case .serious: self = .serious
        case .critical: self = .critical
        @unknown default: self = .nominal
        }
    }
}
