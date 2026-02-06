//
//  SensorMetrics.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Represents system sensor metrics (temperatures, fans, power)
struct SensorMetrics: Codable, Equatable {
    let cpuTemperature: Double?        // CPU temperature in Celsius
    let gpuTemperature: Double?        // GPU temperature in Celsius
    let systemTemperature: Double?     // System/ambient temperature
    let fanSpeeds: [FanInfo]           // Fan information
    let powerUsage: Double?            // System power usage in Watts

    /// Highest temperature across all sensors
    var maxTemperature: Double? {
        [cpuTemperature, gpuTemperature, systemTemperature]
            .compactMap { $0 }
            .max()
    }

    /// Temperature status
    var temperatureStatus: TemperatureStatus {
        guard let maxTemp = maxTemperature else { return .unknown }

        switch maxTemp {
        case ..<60: return .cool
        case 60..<80: return .warm
        case 80..<95: return .hot
        default: return .critical
        }
    }

    /// Zero-value metrics for initialization
    static var zero: SensorMetrics {
        SensorMetrics(
            cpuTemperature: nil,
            gpuTemperature: nil,
            systemTemperature: nil,
            fanSpeeds: [],
            powerUsage: nil
        )
    }

    /// Smart equality - only update if temperature changes by >1°C
    static func == (lhs: SensorMetrics, rhs: SensorMetrics) -> Bool {
        let cpuEqual = abs((lhs.cpuTemperature ?? 0) - (rhs.cpuTemperature ?? 0)) < 1.0
        let gpuEqual = abs((lhs.gpuTemperature ?? 0) - (rhs.gpuTemperature ?? 0)) < 1.0
        return cpuEqual && gpuEqual
    }
}

/// Fan information
struct FanInfo: Codable, Equatable, Identifiable {
    let id: Int                    // Fan index
    let name: String               // Fan name
    let currentSpeed: Int          // Current RPM
    let minSpeed: Int              // Minimum RPM
    let maxSpeed: Int              // Maximum RPM
    let targetSpeed: Int?          // Target RPM (if in manual mode)

    /// Speed percentage (0-100)
    var speedPercentage: Double {
        guard maxSpeed > minSpeed else { return 0 }
        let range = Double(maxSpeed - minSpeed)
        let current = Double(currentSpeed - minSpeed)
        return (current / range) * 100.0
    }
}

/// Temperature status classification
enum TemperatureStatus: String, Codable {
    case unknown    = "Unknown"
    case cool       = "Cool"      // < 60°C
    case warm       = "Warm"      // 60-80°C
    case hot        = "Hot"       // 80-95°C
    case critical   = "Critical"  // > 95°C

    var color: String {
        switch self {
        case .unknown: return "gray"
        case .cool: return "blue"
        case .warm: return "green"
        case .hot: return "orange"
        case .critical: return "red"
        }
    }
}
