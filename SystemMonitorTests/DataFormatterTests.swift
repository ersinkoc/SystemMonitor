//
//  DataFormatterTests.swift
//  SystemMonitorTests
//
//  Created by Claude on 2026-02-06.
//

import XCTest
@testable import SystemMonitor

final class DataFormatterTests: XCTestCase {

    func testFormatBytes() {
        XCTAssertEqual(DataFormatter.formatBytes(0), "0 B")
        XCTAssertEqual(DataFormatter.formatBytes(512), "512 B")
        XCTAssertEqual(DataFormatter.formatBytes(1024), "1.00 KB")
        XCTAssertEqual(DataFormatter.formatBytes(1536), "1.50 KB")
        XCTAssertEqual(DataFormatter.formatBytes(1_048_576), "1.00 MB")
        XCTAssertEqual(DataFormatter.formatBytes(1_073_741_824), "1.00 GB")
        XCTAssertEqual(DataFormatter.formatBytes(1_099_511_627_776), "1.00 TB")
    }

    func testFormatSpeed() {
        XCTAssertEqual(DataFormatter.formatSpeed(0), "0 B/s")
        XCTAssertEqual(DataFormatter.formatSpeed(500), "500 B/s")
        XCTAssertEqual(DataFormatter.formatSpeed(1024), "1.00 KB/s")
        XCTAssertEqual(DataFormatter.formatSpeed(1_048_576), "1.00 MB/s")
        XCTAssertEqual(DataFormatter.formatSpeed(1_073_741_824), "1.00 GB/s")
    }

    func testFormatBytesEdgeCases() {
        // Very large numbers
        XCTAssertEqual(DataFormatter.formatBytes(5_497_558_138_880), "5.00 TB")

        // Negative (should handle gracefully)
        XCTAssertEqual(DataFormatter.formatBytes(-1024), "-1.00 KB")
    }

    func testFormatPercentage() {
        XCTAssertEqual(DataFormatter.formatPercentage(0), "0.0%")
        XCTAssertEqual(DataFormatter.formatPercentage(50.5), "50.5%")
        XCTAssertEqual(DataFormatter.formatPercentage(100), "100.0%")
    }

    func testFormatTemperature() {
        XCTAssertEqual(DataFormatter.formatTemperature(0), "0°C")
        XCTAssertEqual(DataFormatter.formatTemperature(45.7), "45.7°C")
        XCTAssertEqual(DataFormatter.formatTemperature(85), "85.0°C")
        XCTAssertEqual(DataFormatter.formatTemperature(100), "100.0°C")
    }
}
