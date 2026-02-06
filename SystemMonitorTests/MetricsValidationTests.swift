//
//  MetricsValidationTests.swift
//  SystemMonitorTests
//
//  Created by Claude on 2026-02-06.
//

import XCTest
@testable import SystemMonitor

final class MetricsValidationTests: XCTestCase {

    func testCPUMetricsValidation() async {
        let monitor = CPUMonitor()
        let metrics = await monitor.getCurrentMetrics()

        // CPU usage should be 0-100%
        XCTAssertGreaterThanOrEqual(metrics.usage, 0)
        XCTAssertLessThanOrEqual(metrics.usage, 100)

        // Core count should be positive
        XCTAssertGreaterThan(metrics.coreCount, 0)

        // Frequency should be reasonable (>0 MHz)
        if let freq = metrics.frequency {
            XCTAssertGreaterThan(freq, 0)
            XCTAssertLessThan(freq, 10000) // Less than 10 GHz
        }

        // Per-core usage
        for coreUsage in metrics.perCoreUsage {
            XCTAssertGreaterThanOrEqual(coreUsage, 0)
            XCTAssertLessThanOrEqual(coreUsage, 100)
        }
    }

    func testMemoryMetricsValidation() async {
        let monitor = MemoryMonitor()
        let metrics = await monitor.getCurrentMetrics()

        // Total memory should be positive
        XCTAssertGreaterThan(metrics.totalMemory, 0)

        // Used memory should be <= total
        XCTAssertLessThanOrEqual(metrics.usedMemory, metrics.totalMemory)

        // Usage percentage should be 0-100%
        XCTAssertGreaterThanOrEqual(metrics.usagePercentage, 0)
        XCTAssertLessThanOrEqual(metrics.usagePercentage, 100)

        // Individual components should be >= 0
        XCTAssertGreaterThanOrEqual(metrics.activeMemory, 0)
        XCTAssertGreaterThanOrEqual(metrics.inactiveMemory, 0)
        XCTAssertGreaterThanOrEqual(metrics.wiredMemory, 0)
        XCTAssertGreaterThanOrEqual(metrics.compressedMemory, 0)
    }

    func testGPUMetricsValidation() async {
        let monitor = GPUMonitor()
        let metrics = await monitor.getCurrentMetrics()

        // GPU usage should be 0-100%
        XCTAssertGreaterThanOrEqual(metrics.usage, 0)
        XCTAssertLessThanOrEqual(metrics.usage, 100)

        // Memory should be >= 0
        XCTAssertGreaterThanOrEqual(metrics.allocatedMemory, 0)
        XCTAssertGreaterThanOrEqual(metrics.inUseMemory, 0)

        // In-use should not exceed allocated
        XCTAssertLessThanOrEqual(metrics.inUseMemory, metrics.allocatedMemory)
    }

    func testDiskMetricsValidation() async {
        let monitor = DiskMonitor()
        let metrics = await monitor.getCurrentMetrics()

        // Total size should be positive
        XCTAssertGreaterThan(metrics.totalSpace, 0)

        // Used space should be <= total
        XCTAssertLessThanOrEqual(metrics.usedSpace, metrics.totalSpace)

        // Usage percentage should be 0-100%
        XCTAssertGreaterThanOrEqual(metrics.usagePercentage, 0)
        XCTAssertLessThanOrEqual(metrics.usagePercentage, 100)

        // I/O speeds should be >= 0
        XCTAssertGreaterThanOrEqual(metrics.readSpeed, 0)
        XCTAssertGreaterThanOrEqual(metrics.writeSpeed, 0)
    }

    func testNetworkMetricsValidation() async {
        let monitor = NetworkMonitor()
        let metrics = await monitor.getCurrentMetrics()

        // Speeds should be >= 0
        XCTAssertGreaterThanOrEqual(metrics.downloadSpeed, 0)
        XCTAssertGreaterThanOrEqual(metrics.uploadSpeed, 0)

        // Total bytes should be >= 0
        XCTAssertGreaterThanOrEqual(metrics.totalBytesReceived, 0)
        XCTAssertGreaterThanOrEqual(metrics.totalBytesSent, 0)
    }

    func testSensorMetricsValidation() async {
        let monitor = SensorMonitor()
        let metrics = await monitor.getCurrentMetrics()

        // Temperatures should be reasonable (if available)
        if let cpuTemp = metrics.cpuTemperature {
            XCTAssertGreaterThan(cpuTemp, 0)
            XCTAssertLessThan(cpuTemp, 120) // < 120°C
        }

        if let gpuTemp = metrics.gpuTemperature {
            XCTAssertGreaterThan(gpuTemp, 0)
            XCTAssertLessThan(gpuTemp, 120)
        }

        // Fan speeds should be >= 0
        for fan in metrics.fans {
            XCTAssertGreaterThanOrEqual(fan.currentSpeed, 0)
            XCTAssertGreaterThanOrEqual(fan.minSpeed, 0)
            XCTAssertGreaterThanOrEqual(fan.maxSpeed, 0)
            XCTAssertLessThanOrEqual(fan.currentSpeed, fan.maxSpeed)
        }
    }

    func testMetricsPerformance() async {
        let cpu = CPUMonitor()
        let memory = MemoryMonitor()
        let gpu = GPUMonitor()
        let disk = DiskMonitor()
        let network = NetworkMonitor()
        let sensors = SensorMonitor()

        measure {
            Task {
                async let cpuMetrics = cpu.getCurrentMetrics()
                async let memoryMetrics = memory.getCurrentMetrics()
                async let gpuMetrics = gpu.getCurrentMetrics()
                async let diskMetrics = disk.getCurrentMetrics()
                async let networkMetrics = network.getCurrentMetrics()
                async let sensorMetrics = sensors.getCurrentMetrics()

                _ = await (cpuMetrics, memoryMetrics, gpuMetrics, diskMetrics, networkMetrics, sensorMetrics)
            }
        }
    }
}
