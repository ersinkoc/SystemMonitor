//
//  SMCBridge.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation
import IOKit

/// Bridge to Apple SMC (System Management Controller) - Undocumented API
/// Used for reading temperatures, fan speeds, and power consumption
class SMCBridge {

    // MARK: - Constants

    private let KERNEL_INDEX_SMC: UInt32 = 2
    private let SMC_CMD_READ_BYTES: UInt8 = 5
    private let SMC_CMD_WRITE_BYTES: UInt8 = 6
    private let SMC_CMD_READ_INDEX: UInt8 = 8
    private let SMC_CMD_READ_KEYINFO: UInt8 = 9

    // MARK: - Properties

    private var conn: io_connect_t = 0

    // MARK: - Lifecycle

    init() {
        _ = open()
    }

    deinit {
        close()
    }

    // MARK: - Connection Management

    @discardableResult
    func open() -> Bool {
        guard conn == 0 else { return true }

        let service = IOServiceGetMatchingService(
            kIOMainPortDefault,
            IOServiceMatching("AppleSMC")
        )

        guard service != 0 else { return false }
        defer { IOObjectRelease(service) }

        let result = IOServiceOpen(service, mach_task_self_, 0, &conn)
        return result == kIOReturnSuccess
    }

    func close() {
        guard conn != 0 else { return }
        IOServiceClose(conn)
        conn = 0
    }

    // MARK: - Temperature Reading

    /// Get CPU temperature in Celsius
    func getCPUTemperature() -> Double? {
        // Try multiple CPU temperature keys (varies by hardware)
        let cpuKeys = ["TC0P", "TC0F", "TC0D", "TC0E", "TC0c", "Tc0c", "Tp01"]

        for key in cpuKeys {
            if let temp = readTemperature(key: key), temp > 0 && temp < 150 {
                return temp
            }
        }

        return nil
    }

    /// Get GPU temperature in Celsius
    func getGPUTemperature() -> Double? {
        // Try multiple GPU temperature keys
        let gpuKeys = ["TG0P", "TG0D", "TG0p", "Tg0p", "TGDD"]

        for key in gpuKeys {
            if let temp = readTemperature(key: key), temp > 0 && temp < 150 {
                return temp
            }
        }

        return nil
    }

    /// Get system/ambient temperature in Celsius
    func getSystemTemperature() -> Double? {
        let sysKeys = ["Ts0P", "TA0P", "Th0H"]

        for key in sysKeys {
            if let temp = readTemperature(key: key), temp > 0 && temp < 150 {
                return temp
            }
        }

        return nil
    }

    private func readTemperature(key: String) -> Double? {
        guard let bytes = readBytes(key: key, length: 2) else { return nil }

        // SMC temperature format: sp78 (signed fixed point, 7 integer bits, 8 fractional bits)
        let value = (Int16(bytes[0]) << 8) | Int16(bytes[1])
        return Double(value) / 256.0
    }

    // MARK: - Fan Control

    /// Get number of fans
    func getFanCount() -> Int {
        guard let bytes = readBytes(key: "FNum", length: 1) else { return 0 }
        return Int(bytes[0])
    }

    /// Get current fan speed (RPM)
    func getFanSpeed(index: Int) -> Int? {
        let key = String(format: "F%dAc", index)
        guard let bytes = readBytes(key: key, length: 2) else { return nil }

        // FPE2 format (floating point)
        let value = (UInt16(bytes[0]) << 8) | UInt16(bytes[1])
        return Int(value) >> 2
    }

    /// Get minimum fan speed (RPM)
    func getFanMinSpeed(index: Int) -> Int? {
        let key = String(format: "F%dMn", index)
        guard let bytes = readBytes(key: key, length: 2) else { return nil }

        let value = (UInt16(bytes[0]) << 8) | UInt16(bytes[1])
        return Int(value) >> 2
    }

    /// Get maximum fan speed (RPM)
    func getFanMaxSpeed(index: Int) -> Int? {
        let key = String(format: "F%dMx", index)
        guard let bytes = readBytes(key: key, length: 2) else { return nil }

        let value = (UInt16(bytes[0]) << 8) | UInt16(bytes[1])
        return Int(value) >> 2
    }

    /// Set fan to manual mode and target speed
    /// WARNING: Use with caution! Incorrect fan control can damage hardware
    func setFanSpeed(index: Int, speed: Int) -> Bool {
        // First, enable manual mode
        let modeKey = String(format: "F%dMd", index)
        guard writeBytes(key: modeKey, bytes: [0x01]) else { return false }

        // Then set target speed
        let speedKey = String(format: "F%dTg", index)
        let value = UInt16(speed << 2)
        let bytes: [UInt8] = [UInt8(value >> 8), UInt8(value & 0xFF)]

        return writeBytes(key: speedKey, bytes: bytes)
    }

    /// Restore fan to automatic mode
    func setFanAutomatic(index: Int) -> Bool {
        let modeKey = String(format: "F%dMd", index)
        return writeBytes(key: modeKey, bytes: [0x00])
    }

    // MARK: - Power Reading

    /// Get system power consumption in Watts
    func getPowerUsage() -> Double? {
        // Try power keys
        let powerKeys = ["PSTR", "PDTR"]

        for key in powerKeys {
            if let bytes = readBytes(key: key, length: 2) {
                let value = (UInt16(bytes[0]) << 8) | UInt16(bytes[1])
                let power = Double(value) / 256.0
                if power > 0 && power < 500 { // Sanity check
                    return power
                }
            }
        }

        return nil
    }

    // MARK: - Low-Level SMC Access

    private func readBytes(key: String, length: Int) -> [UInt8]? {
        guard conn != 0 else { return nil }
        guard key.count == 4 else { return nil }

        var inputStruct = SMCParamStruct()
        var outputStruct = SMCParamStruct()

        inputStruct.key = fourCharCode(from: key)
        inputStruct.data8 = SMC_CMD_READ_KEYINFO

        let inputSize = MemoryLayout<SMCParamStruct>.size
        var outputSize = inputSize

        var result = IOConnectCallStructMethod(
            conn,
            KERNEL_INDEX_SMC,
            &inputStruct,
            inputSize,
            &outputStruct,
            &outputSize
        )

        guard result == kIOReturnSuccess else { return nil }

        inputStruct.keyInfo = outputStruct.keyInfo
        inputStruct.data8 = SMC_CMD_READ_BYTES

        result = IOConnectCallStructMethod(
            conn,
            KERNEL_INDEX_SMC,
            &inputStruct,
            inputSize,
            &outputStruct,
            &outputSize
        )

        guard result == kIOReturnSuccess else { return nil }

        var bytes: [UInt8] = []
        withUnsafeBytes(of: &outputStruct.bytes) { ptr in
            bytes = Array(ptr.prefix(length))
        }

        return bytes
    }

    private func writeBytes(key: String, bytes: [UInt8]) -> Bool {
        guard conn != 0 else { return false }
        guard key.count == 4 else { return false }

        var inputStruct = SMCParamStruct()
        var outputStruct = SMCParamStruct()

        inputStruct.key = fourCharCode(from: key)
        inputStruct.data8 = SMC_CMD_READ_KEYINFO

        let inputSize = MemoryLayout<SMCParamStruct>.size
        var outputSize = inputSize

        var result = IOConnectCallStructMethod(
            conn,
            KERNEL_INDEX_SMC,
            &inputStruct,
            inputSize,
            &outputStruct,
            &outputSize
        )

        guard result == kIOReturnSuccess else { return false }

        inputStruct.keyInfo = outputStruct.keyInfo
        inputStruct.data8 = SMC_CMD_WRITE_BYTES

        withUnsafeMutableBytes(of: &inputStruct.bytes) { ptr in
            for (index, byte) in bytes.enumerated() {
                guard index < ptr.count else { break }
                ptr[index] = byte
            }
        }

        result = IOConnectCallStructMethod(
            conn,
            KERNEL_INDEX_SMC,
            &inputStruct,
            inputSize,
            &outputStruct,
            &outputSize
        )

        return result == kIOReturnSuccess
    }

    private func fourCharCode(from string: String) -> UInt32 {
        var code: UInt32 = 0
        for (index, char) in string.utf8.enumerated() {
            guard index < 4 else { break }
            code = (code << 8) | UInt32(char)
        }
        return code
    }
}

// MARK: - SMC Structures

private struct SMCParamStruct {
    var key: UInt32 = 0
    var vers = SMCVersion()
    var pLimitData = SMCPLimitData()
    var keyInfo = SMCKeyInfoData()
    var result: UInt8 = 0
    var status: UInt8 = 0
    var data8: UInt8 = 0
    var data32: UInt32 = 0
    var bytes = SMCBytes()
}

private struct SMCVersion {
    var major: UInt8 = 0
    var minor: UInt8 = 0
    var build: UInt8 = 0
    var reserved: UInt8 = 0
    var release: UInt16 = 0
}

private struct SMCPLimitData {
    var version: UInt16 = 0
    var length: UInt16 = 0
    var cpuPLimit: UInt32 = 0
    var gpuPLimit: UInt32 = 0
    var memPLimit: UInt32 = 0
}

private struct SMCKeyInfoData {
    var dataSize: UInt32 = 0
    var dataType: UInt32 = 0
    var dataAttributes: UInt8 = 0
}

private struct SMCBytes {
    var b0: UInt8 = 0
    var b1: UInt8 = 0
    var b2: UInt8 = 0
    var b3: UInt8 = 0
    var b4: UInt8 = 0
    var b5: UInt8 = 0
    var b6: UInt8 = 0
    var b7: UInt8 = 0
    var b8: UInt8 = 0
    var b9: UInt8 = 0
    var b10: UInt8 = 0
    var b11: UInt8 = 0
    var b12: UInt8 = 0
    var b13: UInt8 = 0
    var b14: UInt8 = 0
    var b15: UInt8 = 0
    var b16: UInt8 = 0
    var b17: UInt8 = 0
    var b18: UInt8 = 0
    var b19: UInt8 = 0
    var b20: UInt8 = 0
    var b21: UInt8 = 0
    var b22: UInt8 = 0
    var b23: UInt8 = 0
    var b24: UInt8 = 0
    var b25: UInt8 = 0
    var b26: UInt8 = 0
    var b27: UInt8 = 0
    var b28: UInt8 = 0
    var b29: UInt8 = 0
    var b30: UInt8 = 0
    var b31: UInt8 = 0
}
