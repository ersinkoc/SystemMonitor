//
//  IOKitBridge.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation
import Darwin.Mach

/// Bridge to IOKit C APIs for system metrics
enum IOKitBridge {

    // MARK: - CPU Information

    /// Get host CPU load information
    /// - Returns: CPU load info or nil if failed
    static func getHostCPULoadInfo() -> host_cpu_load_info? {
        var size = mach_msg_type_number_t(
            MemoryLayout<host_cpu_load_info_data_t>.size / MemoryLayout<integer_t>.size
        )

        var cpuLoadInfo = host_cpu_load_info_data_t()

        let result = withUnsafeMutablePointer(to: &cpuLoadInfo) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &size)
            }
        }

        guard result == KERN_SUCCESS else {
            return nil
        }

        // Convert host_cpu_load_info_data_t to our custom host_cpu_load_info
        return host_cpu_load_info(
            cpu_ticks: (
                UInt32(cpuLoadInfo.cpu_ticks.0),
                UInt32(cpuLoadInfo.cpu_ticks.1),
                UInt32(cpuLoadInfo.cpu_ticks.2),
                UInt32(cpuLoadInfo.cpu_ticks.3)
            )
        )
    }

    /// Get processor info for per-core CPU usage
    /// - Returns: Array of per-processor info or nil if failed
    static func getProcessorInfo() -> [processor_cpu_load_info]? {
        var processorCount: natural_t = 0
        var processorInfo: processor_info_array_t?
        var processorInfoCount: mach_msg_type_number_t = 0

        let result = host_processor_info(
            mach_host_self(),
            PROCESSOR_CPU_LOAD_INFO,
            &processorCount,
            &processorInfo,
            &processorInfoCount
        )

        guard result == KERN_SUCCESS,
              let info = processorInfo else {
            return nil
        }

        defer {
            vm_deallocate(
                mach_task_self_,
                vm_address_t(bitPattern: info),
                vm_size_t(processorInfoCount) * vm_size_t(MemoryLayout<integer_t>.size)
            )
        }

        var processors: [processor_cpu_load_info] = []

        for i in 0..<Int(processorCount) {
            let offset = Int(CPU_STATE_MAX) * i
            let cpuLoadInfo = processor_cpu_load_info(
                cpu_ticks: (
                    UInt32(info[offset + Int(CPU_STATE_USER)]),
                    UInt32(info[offset + Int(CPU_STATE_SYSTEM)]),
                    UInt32(info[offset + Int(CPU_STATE_IDLE)]),
                    UInt32(info[offset + Int(CPU_STATE_NICE)])
                )
            )
            processors.append(cpuLoadInfo)
        }

        return processors
    }

    // MARK: - System Information

    /// Get CPU frequency in MHz
    /// - Returns: CPU frequency or 0 if unavailable
    static func getCPUFrequency() -> Double {
        var freq: UInt64 = 0
        var size = MemoryLayout<UInt64>.size

        let result = sysctlbyname("hw.cpufrequency", &freq, &size, nil, 0)

        guard result == 0 else {
            // Fallback: Try hw.cpufrequency_max for Apple Silicon
            var maxFreq: UInt64 = 0
            var maxSize = MemoryLayout<UInt64>.size
            let maxResult = sysctlbyname("hw.cpufrequency_max", &maxFreq, &maxSize, nil, 0)

            if maxResult == 0 {
                return Double(maxFreq) / 1_000_000.0 // Convert to MHz
            }

            return 0
        }

        return Double(freq) / 1_000_000.0 // Convert Hz to MHz
    }

    /// Get number of CPU cores
    /// - Returns: Core count
    static func getCoreCount() -> Int {
        ProcessInfo.processInfo.processorCount
    }

    /// Check if running on Apple Silicon
    /// - Returns: true if ARM-based Mac
    static func isAppleSilicon() -> Bool {
        var sysinfo = utsname()
        uname(&sysinfo)

        let machine = withUnsafePointer(to: &sysinfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) {
                String(validatingUTF8: $0)
            }
        }

        return machine?.starts(with: "arm") ?? false
    }
}

/// CPU load information structure
struct host_cpu_load_info {
    var cpu_ticks: (UInt32, UInt32, UInt32, UInt32)
}

/// Processor-specific CPU load info
struct processor_cpu_load_info {
    var cpu_ticks: (UInt32, UInt32, UInt32, UInt32)

    var user: UInt32 { cpu_ticks.0 }
    var system: UInt32 { cpu_ticks.1 }
    var idle: UInt32 { cpu_ticks.2 }
    var nice: UInt32 { cpu_ticks.3 }

    var total: UInt32 {
        user + system + idle + nice
    }
}
