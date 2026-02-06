//
//  CircularBuffer.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation

/// Fixed-size FIFO circular buffer for efficient time-series data storage
struct CircularBuffer<T> {
    private var buffer: [T]
    private var head: Int = 0
    private let capacity: Int

    /// Initialize with a fixed capacity
    /// - Parameter capacity: Maximum number of elements to store
    init(capacity: Int) {
        self.capacity = capacity
        self.buffer = []
        self.buffer.reserveCapacity(capacity)
    }

    /// Append an element to the buffer
    /// - Parameter element: Element to append
    /// - Note: If buffer is full, oldest element is overwritten
    mutating func append(_ element: T) {
        if buffer.count < capacity {
            buffer.append(element)
        } else {
            buffer[head] = element
            head = (head + 1) % capacity
        }
    }

    /// Get all elements in chronological order
    var array: [T] {
        guard !buffer.isEmpty else { return [] }

        if buffer.count < capacity {
            return buffer
        }

        // Return in order: oldest to newest
        return Array(buffer[head...]) + Array(buffer[..<head])
    }

    /// Number of elements currently stored
    var count: Int {
        buffer.count
    }

    /// Clear all elements
    mutating func clear() {
        buffer.removeAll(keepingCapacity: true)
        head = 0
    }
}
