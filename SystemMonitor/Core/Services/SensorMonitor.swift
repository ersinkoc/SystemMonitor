//
//  SensorMonitor.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Actor for thread-safe sensor monitoring
actor SensorMonitor {

    private let smc = SMCBridge()

    /// Get current sensor metrics
    /// - Returns: SensorMetrics with temperatures and fan data
    func getCurrentMetrics() async -> SensorMetrics {
        // Read temperatures
        let cpuTemp = smc.getCPUTemperature()
        let gpuTemp = smc.getGPUTemperature()
        let sysTemp = smc.getSystemTemperature()

        // Read fan information
        let fanCount = smc.getFanCount()
        var fans: [FanInfo] = []

        for i in 0..<fanCount {
            if let current = smc.getFanSpeed(index: i),
               let min = smc.getFanMinSpeed(index: i),
               let max = smc.getFanMaxSpeed(index: i) {
                let fan = FanInfo(
                    id: i,
                    name: "Fan \(i)",
                    currentSpeed: current,
                    minSpeed: min,
                    maxSpeed: max,
                    targetSpeed: nil
                )
                fans.append(fan)
            }
        }

        // Read power usage
        let power = smc.getPowerUsage()

        return SensorMetrics(
            cpuTemperature: cpuTemp,
            gpuTemperature: gpuTemp,
            systemTemperature: sysTemp,
            fanSpeeds: fans,
            powerUsage: power
        )
    }
}
