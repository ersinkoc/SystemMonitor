//
//  ModelTests.swift
//  SystemMonitorTests
//
//  Created by Claude on 2026-02-07.
//

import XCTest
@testable import SystemMonitor

final class ModelTests: XCTestCase {

    // MARK: - CPUMetrics Tests

    func testCPUMetricsInitialization() {
        let metrics = CPUMetrics(
            usage: 45.5,
            userTime: 30.0,
            systemTime: 15.5,
            idleTime: 54.5,
            frequency: 3200,
            thermalState: .nominal,
            perCoreUsage: [50.0, 40.0, 35.0, 60.0]
        )

        XCTAssertEqual(metrics.usage, 45.5)
        XCTAssertEqual(metrics.userTime, 30.0)
        XCTAssertEqual(metrics.systemTime, 15.5)
        XCTAssertEqual(metrics.idleTime, 54.5)
        XCTAssertEqual(metrics.frequency, 3200)
        XCTAssertEqual(metrics.thermalState, .nominal)
        XCTAssertEqual(metrics.perCoreUsage.count, 4)
    }

    func testCPUMetricsEquatable() {
        let metrics1 = CPUMetrics(
            usage: 45.0,
            userTime: 30.0,
            systemTime: 15.0,
            idleTime: 55.0,
            frequency: 3200,
            thermalState: .nominal,
            perCoreUsage: []
        )

        let metrics2 = CPUMetrics(
            usage: 45.5,  // Small difference
            userTime: 30.0,
            systemTime: 15.0,
            idleTime: 54.5,
            frequency: 3200,
            thermalState: .nominal,
            perCoreUsage: []
        )

        // Should be equal if difference < 1%
        XCTAssertEqual(metrics1, metrics2)
    }

    // MARK: - GPUMetrics Tests

    func testGPUMetricsInitialization() {
        let metrics = GPUMetrics(
            usage: 60.0,
            deviceUtilization: 55.0,
            rendererUtilization: 65.0,
            tilerUtilization: 70.0,
            allocatedMemory: 4_294_967_296,  // 4GB
            inUseMemory: 2_147_483_648,      // 2GB
            name: "Apple M1",
            isAppleSilicon: true
        )

        XCTAssertEqual(metrics.usage, 60.0)
        XCTAssertEqual(metrics.name, "Apple M1")
        XCTAssertTrue(metrics.isAppleSilicon)
        XCTAssertEqual(metrics.memoryUsagePercentage, 50.0, accuracy: 0.1)
    }

    // MARK: - MemoryMetrics Tests

    func testMemoryMetricsInitialization() {
        let totalMemory: UInt64 = 16_000_000_000  // 16GB
        let used: UInt64 = 8_000_000_000          // 8GB

        let metrics = MemoryMetrics(
            total: totalMemory,
            used: used,
            active: 4_000_000_000,
            inactive: 2_000_000_000,
            wired: 2_000_000_000,
            compressed: 500_000_000,
            swapUsed: 0,
            swapTotal: 1_000_000_000
        )

        XCTAssertEqual(metrics.total, totalMemory)
        XCTAssertEqual(metrics.used, used)
        XCTAssertEqual(metrics.usagePercentage, 50.0, accuracy: 0.1)
    }

    func testMemoryMetricsUsagePercentage() {
        let metrics = MemoryMetrics(
            total: 1000,
            used: 750,
            active: 500,
            inactive: 100,
            wired: 150,
            compressed: 50,
            swapUsed: 0,
            swapTotal: 0
        )

        XCTAssertEqual(metrics.usagePercentage, 75.0)
    }

    // MARK: - NetworkMetrics Tests

    func testNetworkMetricsInitialization() {
        let metrics = NetworkMetrics(
            bytesIn: 1_000_000_000,
            bytesOut: 500_000_000,
            downloadSpeed: 125_000_000,  // 1 Gbps = 125 MB/s
            uploadSpeed: 12_500_000,     // 100 Mbps = 12.5 MB/s
            packetsIn: 1_000_000,
            packetsOut: 500_000,
            errorsIn: 0,
            errorsOut: 0
        )

        XCTAssertEqual(metrics.bytesIn, 1_000_000_000)
        XCTAssertEqual(metrics.downloadSpeed, 125_000_000)
        XCTAssertEqual(metrics.packetsIn, 1_000_000)
        XCTAssertEqual(metrics.errorsIn, 0)
    }

    // MARK: - DiskMetrics Tests

    func testDiskMetricsInitialization() {
        let metrics = DiskMetrics(
            totalSpace: 500_000_000_000,    // 500GB
            freeSpace: 250_000_000_000,     // 250GB
            readSpeed: 500_000_000,         // 500 MB/s
            writeSpeed: 250_000_000,        // 250 MB/s
            readBytes: 100_000_000_000,
            writeBytes: 50_000_000_000
        )

        XCTAssertEqual(metrics.totalSpace, 500_000_000_000)
        XCTAssertEqual(metrics.freeSpace, 250_000_000_000)
        XCTAssertEqual(metrics.usedSpace, 250_000_000_000)
        XCTAssertEqual(metrics.usagePercentage, 50.0, accuracy: 0.1)
    }

    // MARK: - SensorMetrics Tests

    func testSensorMetricsInitialization() {
        let metrics = SensorMetrics(
            cpuTemperature: 45.0,
            gpuTemperature: 42.0,
            temperatures: ["CPU": 45.0, "GPU": 42.0],
            fanSpeeds: ["Fan 1": 2000, "Fan 2": 2100],
            powerConsumption: 15.5
        )

        XCTAssertEqual(metrics.cpuTemperature, 45.0)
        XCTAssertEqual(metrics.gpuTemperature, 42.0)
        XCTAssertEqual(metrics.powerConsumption, 15.5)
        XCTAssertEqual(metrics.maxTemperature, 45.0)
    }

    func testSensorMetricsMaxTemperature() {
        let metrics = SensorMetrics(
            cpuTemperature: 50.0,
            gpuTemperature: 55.0,
            temperatures: ["CPU": 50.0, "GPU": 55.0, "System": 48.0],
            fanSpeeds: [:],
            powerConsumption: 20.0
        )

        XCTAssertEqual(metrics.maxTemperature, 55.0)
    }

    // MARK: - SystemMetrics Tests

    func testSystemMetricsInitialization() {
        let cpu = CPUMetrics(
            usage: 50.0,
            userTime: 30.0,
            systemTime: 20.0,
            idleTime: 50.0,
            frequency: 3200,
            thermalState: .nominal,
            perCoreUsage: []
        )

        let gpu = GPUMetrics(
            usage: 30.0,
            deviceUtilization: 25.0,
            rendererUtilization: 30.0,
            tilerUtilization: 35.0,
            allocatedMemory: 8_000_000_000,
            inUseMemory: 2_000_000_000,
            name: "Apple M1",
            isAppleSilicon: true
        )

        let memory = MemoryMetrics(
            total: 16_000_000_000,
            used: 8_000_000_000,
            active: 4_000_000_000,
            inactive: 2_000_000_000,
            wired: 2_000_000_000,
            compressed: 0,
            swapUsed: 0,
            swapTotal: 0
        )

        let disk = DiskMetrics(
            totalSpace: 500_000_000_000,
            freeSpace: 250_000_000_000,
            readSpeed: 500_000_000,
            writeSpeed: 250_000_000,
            readBytes: 0,
            writeBytes: 0
        )

        let network = NetworkMetrics(
            bytesIn: 0,
            bytesOut: 0,
            downloadSpeed: 0,
            uploadSpeed: 0,
            packetsIn: 0,
            packetsOut: 0,
            errorsIn: 0,
            errorsOut: 0
        )

        let sensors = SensorMetrics(
            cpuTemperature: 45.0,
            gpuTemperature: 40.0,
            temperatures: [:],
            fanSpeeds: [:],
            powerConsumption: 15.0
        )

        let systemMetrics = SystemMetrics(
            cpu: cpu,
            gpu: gpu,
            memory: memory,
            disk: disk,
            network: network,
            sensors: sensors,
            timestamp: Date()
        )

        XCTAssertEqual(systemMetrics.cpu.usage, 50.0)
        XCTAssertEqual(systemMetrics.gpu.usage, 30.0)
        XCTAssertEqual(systemMetrics.memory.usagePercentage, 50.0, accuracy: 0.1)
        XCTAssertNotNil(systemMetrics.timestamp)
    }
}
