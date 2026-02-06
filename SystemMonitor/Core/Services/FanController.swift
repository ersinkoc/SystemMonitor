//
//  FanController.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Actor for thread-safe fan control
/// WARNING: Manual fan control can damage hardware if used incorrectly!
actor FanController {

    private let smc = SMCBridge()

    /// Set fan to manual mode with specific speed
    /// - Parameters:
    ///   - index: Fan index (0-based)
    ///   - speed: Target speed in RPM
    /// - Returns: Success status
    func setManualSpeed(index: Int, speed: Int) async -> Bool {
        return smc.setFanSpeed(index: index, speed: speed)
    }

    /// Restore fan to automatic mode
    /// - Parameter index: Fan index (0-based)
    /// - Returns: Success status
    func setAutomatic(index: Int) async -> Bool {
        return smc.setFanAutomatic(index: index)
    }

    /// Restore all fans to automatic mode (safety measure)
    func restoreAllToAutomatic() async {
        let fanCount = smc.getFanCount()
        for i in 0..<fanCount {
            _ = smc.setFanAutomatic(index: i)
        }
    }
}
