//
//  HistoricalData.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation
import SwiftUI

/// Manages historical time-series data for system metrics
@MainActor
class HistoricalData: ObservableObject {
    @Published var cpuHistory: CircularBuffer<Double>
    @Published var gpuHistory: CircularBuffer<Double>
    @Published var memoryHistory: CircularBuffer<UInt64>
    @Published var diskReadHistory: CircularBuffer<Double>
    @Published var diskWriteHistory: CircularBuffer<Double>
    @Published var networkDownloadHistory: CircularBuffer<Double>
    @Published var networkUploadHistory: CircularBuffer<Double>

    private let maxDataPoints: Int

    /// Initialize with a maximum number of data points
    /// - Parameter maxDataPoints: Maximum data points to store (default: 300 = 5 minutes @ 1 second interval)
    init(maxDataPoints: Int = 300) {
        self.maxDataPoints = maxDataPoints
        self.cpuHistory = CircularBuffer(capacity: maxDataPoints)
        self.gpuHistory = CircularBuffer(capacity: maxDataPoints)
        self.memoryHistory = CircularBuffer(capacity: maxDataPoints)
        self.diskReadHistory = CircularBuffer(capacity: maxDataPoints)
        self.diskWriteHistory = CircularBuffer(capacity: maxDataPoints)
        self.networkDownloadHistory = CircularBuffer(capacity: maxDataPoints)
        self.networkUploadHistory = CircularBuffer(capacity: maxDataPoints)
    }

    /// Append CPU usage data point
    /// - Parameter usage: CPU usage percentage (0-100)
    func appendCPU(_ usage: Double) {
        cpuHistory.append(usage)
    }

    /// Append memory usage data point
    /// - Parameter bytes: Memory used in bytes
    func appendMemory(_ bytes: UInt64) {
        memoryHistory.append(bytes)
    }

    /// Append GPU usage data point
    /// - Parameter usage: GPU usage percentage (0-100)
    func appendGPU(_ usage: Double) {
        gpuHistory.append(usage)
    }

    /// Append disk I/O data point
    /// - Parameters:
    ///   - read: Read speed in bytes/second
    ///   - write: Write speed in bytes/second
    func appendDisk(read: Double, write: Double) {
        diskReadHistory.append(read)
        diskWriteHistory.append(write)
    }

    /// Append network data point
    /// - Parameters:
    ///   - download: Download speed in bytes/second
    ///   - upload: Upload speed in bytes/second
    func appendNetwork(download: Double, upload: Double) {
        networkDownloadHistory.append(download)
        networkUploadHistory.append(upload)
    }

    /// Clear all historical data
    func clear() {
        cpuHistory.clear()
        gpuHistory.clear()
        memoryHistory.clear()
        diskReadHistory.clear()
        diskWriteHistory.clear()
        networkDownloadHistory.clear()
        networkUploadHistory.clear()
    }
}
