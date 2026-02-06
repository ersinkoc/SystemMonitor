//
//  CircularBufferTests.swift
//  SystemMonitorTests
//
//  Created by Claude on 2026-02-06.
//

import XCTest
@testable import SystemMonitor

final class CircularBufferTests: XCTestCase {

    func testInitialization() {
        let buffer = CircularBuffer<Int>(capacity: 5)
        XCTAssertEqual(buffer.capacity, 5)
        XCTAssertEqual(buffer.count, 0)
        XCTAssertTrue(buffer.isEmpty)
        XCTAssertEqual(buffer.array, [])
    }

    func testAppendWithinCapacity() {
        var buffer = CircularBuffer<Int>(capacity: 5)

        buffer.append(1)
        buffer.append(2)
        buffer.append(3)

        XCTAssertEqual(buffer.count, 3)
        XCTAssertEqual(buffer.array, [1, 2, 3])
    }

    func testAppendExceedingCapacity() {
        var buffer = CircularBuffer<Int>(capacity: 3)

        buffer.append(1)
        buffer.append(2)
        buffer.append(3)
        buffer.append(4)
        buffer.append(5)

        XCTAssertEqual(buffer.count, 3)
        XCTAssertEqual(buffer.array, [4, 5, 3]) // FIFO - oldest replaced
    }

    func testCircularOverwrite() {
        var buffer = CircularBuffer<String>(capacity: 3)

        buffer.append("A")
        buffer.append("B")
        buffer.append("C")
        XCTAssertEqual(buffer.array, ["A", "B", "C"])

        buffer.append("D")
        XCTAssertEqual(buffer.array, ["D", "B", "C"])

        buffer.append("E")
        XCTAssertEqual(buffer.array, ["D", "E", "C"])

        buffer.append("F")
        XCTAssertEqual(buffer.array, ["D", "E", "F"])
    }

    func testClear() {
        var buffer = CircularBuffer<Int>(capacity: 5)
        buffer.append(1)
        buffer.append(2)
        buffer.append(3)

        buffer.clear()

        XCTAssertEqual(buffer.count, 0)
        XCTAssertTrue(buffer.isEmpty)
        XCTAssertEqual(buffer.array, [])
    }

    func testPerformanceLargeCapacity() {
        var buffer = CircularBuffer<Double>(capacity: 300)

        measure {
            for i in 0..<1000 {
                buffer.append(Double(i))
            }
        }

        XCTAssertEqual(buffer.count, 300)
    }

    func testMemoryConstancy() {
        var buffer = CircularBuffer<Int>(capacity: 100)

        // Fill beyond capacity multiple times
        for i in 0..<1000 {
            buffer.append(i)
        }

        // Capacity should remain fixed
        XCTAssertEqual(buffer.count, 100)

        // Only last 100 items should be present
        let expected = Array(900..<1000)
        XCTAssertEqual(buffer.array, expected)
    }
}
