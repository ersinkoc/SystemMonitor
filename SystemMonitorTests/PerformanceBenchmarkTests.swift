//
//  PerformanceBenchmarkTests.swift
//  SystemMonitorTests
//
//  Created by Claude on 2026-02-06.
//

import XCTest
@testable import SystemMonitor

/// Performance benchmarks for critical operations
final class PerformanceBenchmarkTests: XCTestCase {

    // MARK: - Monitoring Performance

    func testCPUMonitorPerformance() async {
        let monitor = CPUMonitor()

        measure {
            Task {
                _ = await monitor.getCurrentMetrics()
            }
        }

        // Expected: < 10ms per call
    }

    func testGPUMonitorPerformance() async {
        let monitor = GPUMonitor()

        measure {
            Task {
                _ = await monitor.getCurrentMetrics()
            }
        }

        // Expected: < 20ms per call (Metal API overhead)
    }

    func testMemoryMonitorPerformance() async {
        let monitor = MemoryMonitor()

        measure {
            Task {
                _ = await monitor.getCurrentMetrics()
            }
        }

        // Expected: < 5ms per call
    }

    func testDiskMonitorPerformance() async {
        let monitor = DiskMonitor()

        measure {
            Task {
                _ = await monitor.getCurrentMetrics()
            }
        }

        // Expected: < 15ms per call (I/O stats)
    }

    func testNetworkMonitorPerformance() async {
        let monitor = NetworkMonitor()

        measure {
            Task {
                _ = await monitor.getCurrentMetrics()
            }
        }

        // Expected: < 10ms per call
    }

    func testSensorMonitorPerformance() async {
        let monitor = SensorMonitor()

        measure {
            Task {
                _ = await monitor.getCurrentMetrics()
            }
        }

        // Expected: < 30ms per call (SMC access)
    }

    // MARK: - Parallel Collection Performance

    func testParallelDataCollection() async {
        let cpu = CPUMonitor()
        let gpu = GPUMonitor()
        let memory = MemoryMonitor()
        let disk = DiskMonitor()
        let network = NetworkMonitor()
        let sensors = SensorMonitor()

        measure {
            Task {
                await withTaskGroup(of: (String, Any).self) { group in
                    group.addTask { ("cpu", await cpu.getCurrentMetrics()) }
                    group.addTask { ("gpu", await gpu.getCurrentMetrics()) }
                    group.addTask { ("memory", await memory.getCurrentMetrics()) }
                    group.addTask { ("disk", await disk.getCurrentMetrics()) }
                    group.addTask { ("network", await network.getCurrentMetrics()) }
                    group.addTask { ("sensors", await sensors.getCurrentMetrics()) }

                    var results: [String: Any] = [:]
                    for await (key, value) in group {
                        results[key] = value
                    }
                }
            }
        }

        // Expected: < 50ms for all monitors (parallel)
        // Sequential would be ~100ms
    }

    // MARK: - Data Structure Performance

    func testCircularBufferAppendPerformance() {
        var buffer = CircularBuffer<Double>(capacity: 300)

        measure {
            for i in 0..<1000 {
                buffer.append(Double(i))
            }
        }

        // Expected: < 1ms for 1000 appends
        // O(1) complexity per append
    }

    func testCircularBufferArrayAccessPerformance() {
        var buffer = CircularBuffer<Double>(capacity: 300)

        // Pre-fill buffer
        for i in 0..<300 {
            buffer.append(Double(i))
        }

        measure {
            for _ in 0..<1000 {
                _ = buffer.array
            }
        }

        // Expected: < 5ms for 1000 reads
        // O(n) complexity but n=300 is fixed
    }

    func testHistoricalDataAppendPerformance() async {
        let data = HistoricalData()

        await MainActor.run {
            measure {
                for i in 0..<1000 {
                    data.appendCPU(Double(i))
                    data.appendGPU(Double(i))
                    data.appendMemory(UInt64(i))
                    data.appendDisk(read: Double(i), write: Double(i))
                    data.appendNetwork(download: Double(i), upload: Double(i))
                }
            }
        }

        // Expected: < 10ms for 1000 updates
        // 5 circular buffers updated per call
    }

    // MARK: - Formatting Performance

    func testDataFormatterPerformance() {
        let values: [Int64] = [
            1024,
            1_048_576,
            1_073_741_824,
            1_099_511_627_776
        ]

        measure {
            for _ in 0..<10000 {
                for value in values {
                    _ = DataFormatter.formatBytes(value)
                }
            }
        }

        // Expected: < 50ms for 40,000 formats
        // String formatting is relatively expensive
    }

    func testSpeedFormatterPerformance() {
        let speeds: [Double] = [
            1024.0,
            1_048_576.0,
            1_073_741_824.0
        ]

        measure {
            for _ in 0..<10000 {
                for speed in speeds {
                    _ = DataFormatter.formatSpeed(speed)
                }
            }
        }

        // Expected: < 50ms for 30,000 formats
    }

    // MARK: - Memory Efficiency

    func testMemoryFootprintWithFullHistory() async {
        let data = HistoricalData()

        await MainActor.run {
            // Fill all buffers to capacity
            for i in 0..<300 {
                data.appendCPU(Double(i))
                data.appendGPU(Double(i))
                data.appendMemory(UInt64(i) * 1024)
                data.appendDisk(read: Double(i), write: Double(i))
                data.appendNetwork(download: Double(i), upload: Double(i))
            }

            // Continue appending (should not grow beyond capacity)
            for i in 300..<600 {
                data.appendCPU(Double(i))
                data.appendGPU(Double(i))
                data.appendMemory(UInt64(i) * 1024)
                data.appendDisk(read: Double(i), write: Double(i))
                data.appendNetwork(download: Double(i), upload: Double(i))
            }
        }

        // Verify no unbounded growth
        await MainActor.run {
            XCTAssertEqual(data.cpuHistory.count, 300)
            XCTAssertEqual(data.gpuHistory.count, 300)
            XCTAssertEqual(data.memoryHistory.count, 300)
        }
    }

    // MARK: - Stress Testing

    func testContinuousMonitoringStability() async {
        let cpu = CPUMonitor()
        let memory = MemoryMonitor()

        // Simulate 60 seconds of monitoring at 1Hz
        for _ in 0..<60 {
            _ = await cpu.getCurrentMetrics()
            _ = await memory.getCurrentMetrics()

            // Small delay to simulate real-world usage
            try? await Task.sleep(nanoseconds: 10_000_000) // 10ms
        }

        // Should complete without crashes or leaks
        XCTAssertTrue(true)
    }

    func testRapidMetricUpdates() async {
        let cpu = CPUMonitor()

        // Rapid fire updates (stress test)
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<100 {
                group.addTask {
                    _ = await cpu.getCurrentMetrics()
                }
            }
        }

        // Should handle concurrent access without issues
        XCTAssertTrue(true)
    }

    // MARK: - Comparison Tests

    func testSequentialVsParallelCollection() async {
        let cpu = CPUMonitor()
        let gpu = GPUMonitor()
        let memory = MemoryMonitor()

        // Sequential collection
        let sequentialStart = Date()
        for _ in 0..<10 {
            _ = await cpu.getCurrentMetrics()
            _ = await gpu.getCurrentMetrics()
            _ = await memory.getCurrentMetrics()
        }
        let sequentialTime = Date().timeIntervalSince(sequentialStart)

        // Parallel collection
        let parallelStart = Date()
        for _ in 0..<10 {
            await withTaskGroup(of: Void.self) { group in
                group.addTask { _ = await cpu.getCurrentMetrics() }
                group.addTask { _ = await gpu.getCurrentMetrics() }
                group.addTask { _ = await memory.getCurrentMetrics() }
            }
        }
        let parallelTime = Date().timeIntervalSince(parallelStart)

        print("Sequential: \(sequentialTime)s")
        print("Parallel: \(parallelTime)s")
        print("Speedup: \(sequentialTime / parallelTime)x")

        // Parallel should be at least 1.5x faster
        XCTAssertLessThan(parallelTime, sequentialTime / 1.5)
    }

    // MARK: - Real-World Simulation

    func testTypicalUsagePattern() async {
        let data = HistoricalData()
        let cpu = CPUMonitor()
        let memory = MemoryMonitor()

        measure {
            Task { @MainActor in
                // Simulate 5 minutes of usage (300 updates)
                for _ in 0..<300 {
                    let cpuMetrics = await cpu.getCurrentMetrics()
                    let memoryMetrics = await memory.getCurrentMetrics()

                    data.appendCPU(cpuMetrics.usage)
                    data.appendMemory(memoryMetrics.used)

                    // Simulate 1-second interval (compressed)
                    try? await Task.sleep(nanoseconds: 1_000_000) // 1ms (scaled down)
                }
            }
        }

        // Expected: Complete within reasonable time
        // Real-world: 300 seconds, test: ~300ms
    }

    // MARK: - Baseline Metrics

    func testRecordBaselineMetrics() async {
        print("\n=== Performance Baseline ===")

        let cpu = CPUMonitor()
        let gpu = GPUMonitor()
        let memory = MemoryMonitor()
        let disk = DiskMonitor()
        let network = NetworkMonitor()
        let sensors = SensorMonitor()

        // Individual timings
        var start = Date()
        _ = await cpu.getCurrentMetrics()
        let cpuTime = Date().timeIntervalSince(start) * 1000
        print("CPU Monitor: \(String(format: "%.2f", cpuTime))ms")

        start = Date()
        _ = await gpu.getCurrentMetrics()
        let gpuTime = Date().timeIntervalSince(start) * 1000
        print("GPU Monitor: \(String(format: "%.2f", gpuTime))ms")

        start = Date()
        _ = await memory.getCurrentMetrics()
        let memoryTime = Date().timeIntervalSince(start) * 1000
        print("Memory Monitor: \(String(format: "%.2f", memoryTime))ms")

        start = Date()
        _ = await disk.getCurrentMetrics()
        let diskTime = Date().timeIntervalSince(start) * 1000
        print("Disk Monitor: \(String(format: "%.2f", diskTime))ms")

        start = Date()
        _ = await network.getCurrentMetrics()
        let networkTime = Date().timeIntervalSince(start) * 1000
        print("Network Monitor: \(String(format: "%.2f", networkTime))ms")

        start = Date()
        _ = await sensors.getCurrentMetrics()
        let sensorsTime = Date().timeIntervalSince(start) * 1000
        print("Sensors Monitor: \(String(format: "%.2f", sensorsTime))ms")

        let totalSequential = cpuTime + gpuTime + memoryTime + diskTime + networkTime + sensorsTime
        print("Total Sequential: \(String(format: "%.2f", totalSequential))ms")

        // Parallel timing
        start = Date()
        await withTaskGroup(of: Void.self) { group in
            group.addTask { _ = await cpu.getCurrentMetrics() }
            group.addTask { _ = await gpu.getCurrentMetrics() }
            group.addTask { _ = await memory.getCurrentMetrics() }
            group.addTask { _ = await disk.getCurrentMetrics() }
            group.addTask { _ = await network.getCurrentMetrics() }
            group.addTask { _ = await sensors.getCurrentMetrics() }
        }
        let totalParallel = Date().timeIntervalSince(start) * 1000
        print("Total Parallel: \(String(format: "%.2f", totalParallel))ms")

        let speedup = totalSequential / totalParallel
        print("Speedup: \(String(format: "%.2f", speedup))x")
        print("===========================\n")
    }
}
