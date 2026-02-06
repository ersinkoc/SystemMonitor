//
//  MonitoringManager.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation
import SwiftUI
import Combine

/// Central coordinator for all system monitoring services
@MainActor
class MonitoringManager: ObservableObject {
    static let shared = MonitoringManager()

    @Published private(set) var currentMetrics: SystemMetrics?
    @Published private(set) var historicalData = HistoricalData()
    @Published private(set) var isMonitoring = false

    private let cpuMonitor = CPUMonitor()
    private let gpuMonitor = GPUMonitor()
    private let memoryMonitor = MemoryMonitor()
    private let diskMonitor = DiskMonitor()
    private let networkMonitor = NetworkMonitor()
    private let sensorMonitor = SensorMonitor()

    private var updateTimer: Timer?
    private var lastUpdateTime = Date()
    private let minimumUpdateInterval: TimeInterval = 0.5
    private let notificationManager = NotificationManager.shared
    private let settings = AppSettings.shared
    private var isPopoverVisible = true // Tracked by MenuBarManager
    private var cancellables = Set<AnyCancellable>()

    private init() {
        // Observe settings changes
        settings.objectWillChange
            .sink { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.updateTimerInterval()
                }
            }
            .store(in: &cancellables)
    }

    /// Update popover visibility state for performance optimization
    func setPopoverVisible(_ visible: Bool) {
        isPopoverVisible = visible
        updateTimerInterval()
    }

    /// Update timer interval based on settings and popover state
    private func updateTimerInterval() {
        updateTimer?.invalidate()
        updateTimer = nil

        if isMonitoring {
            // Use slower update rate when popover is hidden (background mode)
            let interval = isPopoverVisible ? settings.updateInterval : max(settings.updateInterval, 5.0)

            updateTimer = Timer.scheduledTimer(
                withTimeInterval: interval,
                repeats: true
            ) { [weak self] _ in
                Task { @MainActor [weak self] in
                    await self?.updateMetrics()
                }
            }
        }
    }

    /// Start monitoring system metrics
    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true

        // Create timer on main thread with settings interval
        updateTimer = Timer.scheduledTimer(
            withTimeInterval: settings.updateInterval,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                await self?.updateMetrics()
            }
        }

        // Immediate first update
        Task {
            await updateMetrics()
        }
    }

    /// Stop monitoring system metrics
    func stopMonitoring() {
        updateTimer?.invalidate()
        updateTimer = nil
        isMonitoring = false
    }

    // MARK: - Private Methods

    private func updateMetrics() async {
        // Throttle updates
        let now = Date()
        guard now.timeIntervalSince(lastUpdateTime) >= minimumUpdateInterval else {
            return
        }
        lastUpdateTime = now

        // Parallel data collection using Task Group
        let metrics = await withTaskGroup(
            of: (String, Any).self,
            returning: [String: Any].self
        ) { group in
            group.addTask { ("cpu", await self.cpuMonitor.getCurrentMetrics()) }
            group.addTask { ("gpu", await self.gpuMonitor.getCurrentMetrics()) }
            group.addTask { ("memory", await self.memoryMonitor.getCurrentMetrics()) }
            group.addTask { ("disk", await self.diskMonitor.getCurrentMetrics()) }
            group.addTask { ("network", await self.networkMonitor.getCurrentMetrics()) }
            group.addTask { ("sensors", await self.sensorMonitor.getCurrentMetrics()) }

            var results: [String: Any] = [:]
            for await (key, value) in group {
                results[key] = value
            }
            return results
        }

        guard let cpuMetrics = metrics["cpu"] as? CPUMetrics,
              let gpuMetrics = metrics["gpu"] as? GPUMetrics,
              let memoryMetrics = metrics["memory"] as? MemoryMetrics,
              let diskMetrics = metrics["disk"] as? DiskMetrics,
              let networkMetrics = metrics["network"] as? NetworkMetrics,
              let sensorMetrics = metrics["sensors"] as? SensorMetrics else {
            return
        }

        // Create system metrics snapshot
        let systemMetrics = SystemMetrics(
            cpu: cpuMetrics,
            gpu: gpuMetrics,
            memory: memoryMetrics,
            disk: diskMetrics,
            network: networkMetrics,
            sensors: sensorMetrics,
            timestamp: now
        )

        // Update published properties
        currentMetrics = systemMetrics

        // Update historical data
        historicalData.appendCPU(cpuMetrics.usage)
        historicalData.appendGPU(gpuMetrics.usage)
        historicalData.appendMemory(memoryMetrics.used)
        historicalData.appendDisk(read: diskMetrics.readSpeed, write: diskMetrics.writeSpeed)
        historicalData.appendNetwork(
            download: networkMetrics.downloadSpeed,
            upload: networkMetrics.uploadSpeed
        )

        // Check alert thresholds
        notificationManager.checkThresholds(metrics: systemMetrics)
    }
}
