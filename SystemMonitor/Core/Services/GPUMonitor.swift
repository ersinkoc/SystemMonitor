//
//  GPUMonitor.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation
import IOKit
import Metal

/// Actor for thread-safe GPU monitoring
actor GPUMonitor {

    private var metalDevice: MTLDevice?

    init() {
        // Get default Metal device
        metalDevice = MTLCreateSystemDefaultDevice()
    }

    /// Get current GPU metrics
    /// - Returns: GPUMetrics with current usage data
    func getCurrentMetrics() async -> GPUMetrics {
        if IOKitBridge.isAppleSilicon() {
            return await getAppleSiliconGPUMetrics()
        } else {
            return await getIntelGPUMetrics()
        }
    }

    // MARK: - Apple Silicon GPU

    private func getAppleSiliconGPUMetrics() async -> GPUMetrics {
        // Get GPU name from Metal
        let gpuName = metalDevice?.name ?? "Apple GPU"

        // Try to get GPU stats from IORegistry
        let (deviceUtil, rendererUtil, tilerUtil) = getAppleSiliconUtilization()

        // Get GPU memory info
        let (allocatedMemory, inUseMemory) = getGPUMemoryInfo()

        // Calculate overall usage (average of utilizations)
        let usage = (deviceUtil + rendererUtil + tilerUtil) / 3.0

        return GPUMetrics(
            usage: usage,
            deviceUtilization: deviceUtil,
            rendererUtilization: rendererUtil,
            tilerUtilization: tilerUtil,
            allocatedMemory: allocatedMemory,
            inUseMemory: inUseMemory,
            name: gpuName,
            isAppleSilicon: true
        )
    }

    private func getAppleSiliconUtilization() -> (device: Double, renderer: Double, tiler: Double) {
        // Note: Apple Silicon GPU utilization is not directly exposed via public APIs
        // We can try to get stats from IORegistry, but they may not be available

        var deviceUtil: Double = 0
        var rendererUtil: Double = 0
        var tilerUtil: Double = 0

        // Try to get AGXAccelerator service
        let matching = IOServiceMatching("AGXAccelerator")
        var iterator: io_iterator_t = 0

        guard IOServiceGetMatchingServices(kIOMainPortDefault, matching, &iterator) == KERN_SUCCESS else {
            return (0, 0, 0)
        }

        defer { IOObjectRelease(iterator) }

        let service = IOIteratorNext(iterator)
        guard service != 0 else { return (0, 0, 0) }
        defer { IOObjectRelease(service) }

        // Try to get PerformanceStatistics
        var properties: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(service, &properties, kCFAllocatorDefault, 0) == KERN_SUCCESS,
              let props = properties?.takeRetainedValue() as? [String: Any] else {
            return (0, 0, 0)
        }

        // Look for PerformanceStatistics dictionary
        if let perfStats = props["PerformanceStatistics"] as? [String: Any] {
            // Try to extract utilization values (these keys may vary by hardware)
            if let deviceActivity = perfStats["Device Utilization %"] as? Double {
                deviceUtil = deviceActivity
            }
            if let rendererActivity = perfStats["Renderer Utilization %"] as? Double {
                rendererUtil = rendererActivity
            }
            if let tilerActivity = perfStats["Tiler Utilization %"] as? Double {
                tilerUtil = tilerActivity
            }
        }

        return (deviceUtil, rendererUtil, tilerUtil)
    }

    // MARK: - Intel GPU

    private func getIntelGPUMetrics() async -> GPUMetrics {
        // Get GPU name from Metal
        let gpuName = metalDevice?.name ?? "Intel GPU"

        // Intel GPU monitoring through IORegistry
        let utilization = getIntelGPUUtilization()
        let (allocatedMemory, inUseMemory) = getGPUMemoryInfo()

        return GPUMetrics(
            usage: utilization,
            deviceUtilization: utilization,
            rendererUtilization: 0,
            tilerUtilization: 0,
            allocatedMemory: allocatedMemory,
            inUseMemory: inUseMemory,
            name: gpuName,
            isAppleSilicon: false
        )
    }

    private func getIntelGPUUtilization() -> Double {
        // Try to get Intel GPU service
        let matching = IOServiceMatching("IntelAccelerator")
        var iterator: io_iterator_t = 0

        guard IOServiceGetMatchingServices(kIOMainPortDefault, matching, &iterator) == KERN_SUCCESS else {
            return 0
        }

        defer { IOObjectRelease(iterator) }

        let service = IOIteratorNext(iterator)
        guard service != 0 else { return 0 }
        defer { IOObjectRelease(service) }

        // Try to read GPU stats
        var properties: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(service, &properties, kCFAllocatorDefault, 0) == KERN_SUCCESS,
              let props = properties?.takeRetainedValue() as? [String: Any] else {
            return 0
        }

        // Look for GPU utilization (key names may vary)
        if let perfStats = props["PerformanceStatistics"] as? [String: Any],
           let utilization = perfStats["GPU Core Utilization"] as? Double {
            return utilization
        }

        return 0
    }

    // MARK: - GPU Memory

    private func getGPUMemoryInfo() -> (allocated: UInt64, inUse: UInt64) {
        guard let device = metalDevice else {
            return (0, 0)
        }

        // Get recommended working set size (total available GPU memory)
        let recommendedMaxWorkingSet = device.recommendedMaxWorkingSetSize

        // For Apple Silicon, GPU shares system memory
        // We can estimate in-use memory, but it's not directly available
        // Use a fraction of system memory as approximation
        if IOKitBridge.isAppleSilicon() {
            let systemMemory = ProcessInfo.processInfo.physicalMemory
            let allocatedGPUMemory = recommendedMaxWorkingSet > 0 ? UInt64(recommendedMaxWorkingSet) : systemMemory / 3
            let inUseMemory = allocatedGPUMemory / 10 // Rough estimate

            return (allocatedGPUMemory, inUseMemory)
        } else {
            // For discrete GPUs, try to get actual VRAM
            let allocatedMemory = recommendedMaxWorkingSet > 0 ? UInt64(recommendedMaxWorkingSet) : 0
            return (allocatedMemory, 0)
        }
    }
}
