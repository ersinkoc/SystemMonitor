//
//  NetworkMonitor.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation
import Darwin

/// Actor for thread-safe network monitoring
actor NetworkMonitor {

    private var previousBytesIn: UInt64 = 0
    private var previousBytesOut: UInt64 = 0
    private var lastUpdateTime = Date()

    /// Get current network metrics
    /// - Returns: NetworkMetrics with current usage data
    func getCurrentMetrics() async -> NetworkMetrics {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0 else {
            return .zero
        }

        defer { freeifaddrs(ifaddr) }

        var totalBytesIn: UInt64 = 0
        var totalBytesOut: UInt64 = 0

        var ptr = ifaddr
        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }

            guard let interface = ptr?.pointee,
                  let addr = interface.ifa_addr,
                  addr.pointee.sa_family == UInt8(AF_LINK) else {
                continue
            }

            // Get interface name
            let name = String(cString: interface.ifa_name)

            // Only count en interfaces (WiFi/Ethernet)
            // en0 = primary interface, en1 = secondary, etc.
            guard name.hasPrefix("en") else { continue }

            // Get interface data
            guard let data = interface.ifa_data else { continue }
            let ifData = data.assumingMemoryBound(to: if_data.self).pointee

            totalBytesIn += UInt64(ifData.ifi_ibytes)
            totalBytesOut += UInt64(ifData.ifi_obytes)
        }

        // Calculate speed
        let now = Date()
        let timeDelta = now.timeIntervalSince(lastUpdateTime)

        let downloadSpeed: Double
        let uploadSpeed: Double

        if previousBytesIn > 0 && timeDelta > 0 {
            let bytesDeltaIn = totalBytesIn > previousBytesIn ? totalBytesIn - previousBytesIn : 0
            let bytesDeltaOut = totalBytesOut > previousBytesOut ? totalBytesOut - previousBytesOut : 0

            downloadSpeed = Double(bytesDeltaIn) / timeDelta
            uploadSpeed = Double(bytesDeltaOut) / timeDelta
        } else {
            downloadSpeed = 0
            uploadSpeed = 0
        }

        // Update state
        previousBytesIn = totalBytesIn
        previousBytesOut = totalBytesOut
        lastUpdateTime = now

        return NetworkMetrics(
            bytesIn: totalBytesIn,
            bytesOut: totalBytesOut,
            downloadSpeed: downloadSpeed,
            uploadSpeed: uploadSpeed
        )
    }
}
