//
//  CPUMonitor.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Actor for thread-safe CPU monitoring
actor CPUMonitor {

    private var previousLoadInfo: host_cpu_load_info?
    private var previousProcessorInfo: [processor_cpu_load_info]?

    /// Get current CPU metrics
    /// - Returns: CPUMetrics with current usage data
    func getCurrentMetrics() async -> CPUMetrics {
        guard let currentInfo = IOKitBridge.getHostCPULoadInfo() else {
            return .zero
        }

        // Get per-core info
        let currentProcessorInfo = IOKitBridge.getProcessorInfo() ?? []

        // Calculate overall CPU usage
        let usage: Double
        if let previous = previousLoadInfo {
            usage = calculateUsage(current: currentInfo, previous: previous)
        } else {
            usage = 0
        }

        // Calculate per-core usage
        let perCoreUsage: [Double]
        if let previousProcs = previousProcessorInfo, previousProcs.count == currentProcessorInfo.count {
            perCoreUsage = zip(currentProcessorInfo, previousProcs).map { current, previous in
                calculateCoreUsage(current: current, previous: previous)
            }
        } else {
            perCoreUsage = []
        }

        // Store for next iteration
        previousLoadInfo = currentInfo
        previousProcessorInfo = currentProcessorInfo

        // Get additional metrics
        let frequency = IOKitBridge.getCPUFrequency()
        let thermalState = ThermalState(from: ProcessInfo.processInfo.thermalState)

        // Calculate time breakdown
        let (userTime, systemTime, idleTime) = calculateTimeBreakdown(
            current: currentInfo,
            previous: previousLoadInfo
        )

        return CPUMetrics(
            usage: usage,
            perCoreUsage: perCoreUsage,
            frequency: frequency,
            temperature: nil, // Will be implemented with SMC in Phase 4
            userTime: userTime,
            systemTime: systemTime,
            idleTime: idleTime,
            thermalState: thermalState
        )
    }

    // MARK: - Private Helpers

    private func calculateUsage(current: host_cpu_load_info, previous: host_cpu_load_info) -> Double {
        let userTicks = current.cpu_ticks.0 - previous.cpu_ticks.0
        let systemTicks = current.cpu_ticks.1 - previous.cpu_ticks.1
        let idleTicks = current.cpu_ticks.2 - previous.cpu_ticks.2
        let niceTicks = current.cpu_ticks.3 - previous.cpu_ticks.3

        let totalTicks = userTicks + systemTicks + idleTicks + niceTicks

        guard totalTicks > 0 else { return 0 }

        let usedTicks = userTicks + systemTicks + niceTicks
        return Double(usedTicks) / Double(totalTicks) * 100.0
    }

    private func calculateCoreUsage(current: processor_cpu_load_info, previous: processor_cpu_load_info) -> Double {
        let userDelta = current.user - previous.user
        let systemDelta = current.system - previous.system
        let idleDelta = current.idle - previous.idle
        let niceDelta = current.nice - previous.nice

        let totalDelta = userDelta + systemDelta + idleDelta + niceDelta

        guard totalDelta > 0 else { return 0 }

        let usedDelta = userDelta + systemDelta + niceDelta
        return Double(usedDelta) / Double(totalDelta) * 100.0
    }

    private func calculateTimeBreakdown(
        current: host_cpu_load_info,
        previous: host_cpu_load_info?
    ) -> (user: Double, system: Double, idle: Double) {
        guard let previous = previous else {
            return (0, 0, 100)
        }

        let userTicks = current.cpu_ticks.0 - previous.cpu_ticks.0
        let systemTicks = current.cpu_ticks.1 - previous.cpu_ticks.1
        let idleTicks = current.cpu_ticks.2 - previous.cpu_ticks.2
        let niceTicks = current.cpu_ticks.3 - previous.cpu_ticks.3

        let totalTicks = userTicks + systemTicks + idleTicks + niceTicks

        guard totalTicks > 0 else {
            return (0, 0, 100)
        }

        let userPercent = Double(userTicks + niceTicks) / Double(totalTicks) * 100.0
        let systemPercent = Double(systemTicks) / Double(totalTicks) * 100.0
        let idlePercent = Double(idleTicks) / Double(totalTicks) * 100.0

        return (userPercent, systemPercent, idlePercent)
    }
}
