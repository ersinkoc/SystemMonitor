//
//  DiskMonitor.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation
import Darwin

/// Actor for thread-safe disk monitoring
actor DiskMonitor {

    private var previousReadBytes: UInt64 = 0
    private var previousWriteBytes: UInt64 = 0
    private var lastUpdateTime = Date()

    /// Get current disk metrics
    /// - Returns: DiskMetrics with current usage data
    func getCurrentMetrics() async -> DiskMetrics {
        // Get disk space info
        let (totalSpace, freeSpace, usedSpace) = getDiskSpaceInfo()

        // Get disk I/O stats
        let (readBytes, writeBytes) = getDiskIOStats()

        // Calculate speed
        let now = Date()
        let timeDelta = now.timeIntervalSince(lastUpdateTime)

        let readSpeed: Double
        let writeSpeed: Double

        if previousReadBytes > 0 && timeDelta > 0 {
            let readDelta = readBytes > previousReadBytes ? readBytes - previousReadBytes : 0
            let writeDelta = writeBytes > previousWriteBytes ? writeBytes - previousWriteBytes : 0

            readSpeed = Double(readDelta) / timeDelta
            writeSpeed = Double(writeDelta) / timeDelta
        } else {
            readSpeed = 0
            writeSpeed = 0
        }

        // Update state
        previousReadBytes = readBytes
        previousWriteBytes = writeBytes
        lastUpdateTime = now

        return DiskMetrics(
            totalSpace: totalSpace,
            freeSpace: freeSpace,
            usedSpace: usedSpace,
            readBytes: readBytes,
            writeBytes: writeBytes,
            readSpeed: readSpeed,
            writeSpeed: writeSpeed,
            mountPoint: "/"
        )
    }

    // MARK: - Private Helpers

    private func getDiskSpaceInfo() -> (total: UInt64, free: UInt64, used: UInt64) {
        let fileManager = FileManager.default

        guard let attributes = try? fileManager.attributesOfFileSystem(forPath: "/") else {
            return (0, 0, 0)
        }

        let totalSpace = (attributes[.systemSize] as? NSNumber)?.uint64Value ?? 0
        let freeSpace = (attributes[.systemFreeSize] as? NSNumber)?.uint64Value ?? 0
        let usedSpace = totalSpace > freeSpace ? totalSpace - freeSpace : 0

        return (totalSpace, freeSpace, usedSpace)
    }

    private func getDiskIOStats() -> (read: UInt64, write: UInt64) {
        // Get disk I/O statistics using sysctl
        var readBytes: UInt64 = 0
        var writeBytes: UInt64 = 0

        // Try to read I/O statistics
        // Note: macOS doesn't expose disk I/O stats easily via public APIs
        // We use a best-effort approach with IOKit

        let matching = IOServiceMatching("IOBlockStorageDriver")
        var iterator: io_iterator_t = 0

        guard IOServiceGetMatchingServices(kIOMainPortDefault, matching, &iterator) == KERN_SUCCESS else {
            return (0, 0)
        }

        defer { IOObjectRelease(iterator) }

        var service = IOIteratorNext(iterator)
        while service != 0 {
            defer {
                IOObjectRelease(service)
                service = IOIteratorNext(iterator)
            }

            var properties: Unmanaged<CFMutableDictionary>?
            guard IORegistryEntryCreateCFProperties(service, &properties, kCFAllocatorDefault, 0) == KERN_SUCCESS,
                  let props = properties?.takeRetainedValue() as? [String: Any] else {
                continue
            }

            // Look for Statistics dictionary
            if let stats = props["Statistics"] as? [String: Any] {
                if let read = stats["Bytes (Read)"] as? UInt64 {
                    readBytes += read
                }
                if let write = stats["Bytes (Write)"] as? UInt64 {
                    writeBytes += write
                }
            }
        }

        return (readBytes, writeBytes)
    }
}
