//
//  SystemMetrics.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Container for all system metrics
struct SystemMetrics {
    let cpu: CPUMetrics
    let gpu: GPUMetrics
    let memory: MemoryMetrics
    let disk: DiskMetrics
    let network: NetworkMetrics
    let sensors: SensorMetrics
    let timestamp: Date

    /// Zero-value metrics for initialization
    static var zero: SystemMetrics {
        SystemMetrics(
            cpu: .zero,
            gpu: .zero,
            memory: .zero,
            disk: .zero,
            network: .zero,
            sensors: .zero,
            timestamp: Date()
        )
    }
}
