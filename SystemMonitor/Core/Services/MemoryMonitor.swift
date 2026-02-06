//
//  MemoryMonitor.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation
import Darwin.Mach

/// Actor for thread-safe memory monitoring
actor MemoryMonitor {

    /// Get current memory metrics
    /// - Returns: MemoryMetrics with current usage data
    func getCurrentMetrics() async -> MemoryMetrics {
        // Get VM statistics
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(
            MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size
        )

        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }

        guard result == KERN_SUCCESS else {
            return .zero
        }

        // Get page size
        let pageSize = UInt64(vm_kernel_page_size)

        // Calculate memory values
        let active = UInt64(stats.active_count) * pageSize
        let inactive = UInt64(stats.inactive_count) * pageSize
        let wired = UInt64(stats.wire_count) * pageSize
        let compressed = UInt64(stats.compressor_page_count) * pageSize

        // Calculate used memory (active + wired + compressed)
        // Note: Inactive memory can be reclaimed, so we don't count it as "used"
        let used = active + wired + compressed

        // Get total physical memory
        let total = ProcessInfo.processInfo.physicalMemory

        // Get swap usage
        let (swapUsed, swapTotal) = getSwapInfo()

        return MemoryMetrics(
            total: total,
            used: used,
            active: active,
            inactive: inactive,
            wired: wired,
            compressed: compressed,
            swapUsed: swapUsed,
            swapTotal: swapTotal
        )
    }

    // MARK: - Private Helpers

    private func getSwapInfo() -> (used: UInt64, total: UInt64) {
        var swapUsage = xsw_usage()
        var size = MemoryLayout<xsw_usage>.size

        let result = sysctlbyname("vm.swapusage", &swapUsage, &size, nil, 0)

        guard result == 0 else {
            return (0, 0)
        }

        return (swapUsage.xsu_used, swapUsage.xsu_total)
    }
}
