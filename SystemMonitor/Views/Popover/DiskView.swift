//
//  DiskView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

struct DiskView: View {
    @EnvironmentObject var manager: MonitoringManager

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Disk Space Card
                VStack(alignment: .leading, spacing: 8) {
                    Text("Disk Space")
                        .font(.headline)

                    HStack {
                        VStack(alignment: .leading) {
                            Text(String(format: "%.1f%%", usagePercentage))
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(usageColor)

                            Text("\(formatBytes(usedSpace)) of \(formatBytes(totalSpace))")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        ProgressRingView(
                            value: usagePercentage / 100.0,
                            color: usageColor,
                            lineWidth: 12
                        )
                        .frame(width: 80, height: 80)
                    }

                    // Space breakdown bar
                    GeometryReader { geometry in
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(usageColor)
                                .frame(width: geometry.size.width * CGFloat(usagePercentage / 100.0))

                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: geometry.size.width * CGFloat(freePercentage / 100.0))
                        }
                    }
                    .frame(height: 8)
                    .cornerRadius(4)

                    HStack {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(usageColor)
                                .frame(width: 8, height: 8)
                            Text("Used: \(formatBytes(usedSpace))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 8, height: 8)
                            Text("Free: \(formatBytes(freeSpace))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // I/O Activity
                VStack(alignment: .leading, spacing: 8) {
                    Text("Disk I/O")
                        .font(.headline)

                    HStack(spacing: 24) {
                        // Read
                        VStack(alignment: .leading) {
                            HStack {
                                Image(systemName: "arrow.down.circle.fill")
                                    .foregroundColor(.blue)
                                Text("Read")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }

                            Text(readSpeed)
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.blue)
                        }

                        Spacer()

                        // Write
                        VStack(alignment: .trailing) {
                            HStack {
                                Text("Write")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Image(systemName: "arrow.up.circle.fill")
                                    .foregroundColor(.orange)
                            }

                            Text(writeSpeed)
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.orange)
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Read History Chart
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "arrow.down")
                            .foregroundColor(.blue)
                        Text("Read History (5 min)")
                            .font(.headline)
                    }

                    LineChartView(
                        data: readHistory,
                        color: .blue
                    )
                    .frame(height: 100)

                    Text("Peak: \(formatSpeed(readHistory.max() ?? 0))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Write History Chart
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "arrow.up")
                            .foregroundColor(.orange)
                        Text("Write History (5 min)")
                            .font(.headline)
                    }

                    LineChartView(
                        data: writeHistory,
                        color: .orange
                    )
                    .frame(height: 100)

                    Text("Peak: \(formatSpeed(writeHistory.max() ?? 0))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Total Data Transferred
                VStack(alignment: .leading, spacing: 8) {
                    Text("Total Data Transferred")
                        .font(.headline)

                    HStack {
                        VStack(alignment: .leading) {
                            Text("Read")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text(formatBytes(readBytes))
                                .font(.title3.monospacedDigit())
                                .foregroundColor(.blue)
                        }

                        Spacer()

                        VStack(alignment: .trailing) {
                            Text("Written")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text(formatBytes(writeBytes))
                                .font(.title3.monospacedDigit())
                                .foregroundColor(.orange)
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Mount Point Info
                VStack(alignment: .leading, spacing: 8) {
                    Text("Volume Information")
                        .font(.headline)

                    MetricRow(label: "Mount Point", value: mountPoint)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
            }
            .padding()
        }
    }

    // MARK: - Computed Properties

    private var totalSpace: UInt64 {
        manager.currentMetrics?.disk.totalSpace ?? 0
    }

    private var freeSpace: UInt64 {
        manager.currentMetrics?.disk.freeSpace ?? 0
    }

    private var usedSpace: UInt64 {
        manager.currentMetrics?.disk.usedSpace ?? 0
    }

    private var usagePercentage: Double {
        manager.currentMetrics?.disk.usagePercentage ?? 0
    }

    private var freePercentage: Double {
        manager.currentMetrics?.disk.freePercentage ?? 0
    }

    private var readBytes: UInt64 {
        manager.currentMetrics?.disk.readBytes ?? 0
    }

    private var writeBytes: UInt64 {
        manager.currentMetrics?.disk.writeBytes ?? 0
    }

    private var readSpeed: String {
        manager.currentMetrics?.disk.readSpeedFormatted ?? "0 B/s"
    }

    private var writeSpeed: String {
        manager.currentMetrics?.disk.writeSpeedFormatted ?? "0 B/s"
    }

    private var mountPoint: String {
        manager.currentMetrics?.disk.mountPoint ?? "/"
    }

    private var readHistory: [Double] {
        manager.historicalData.diskReadHistory.array
    }

    private var writeHistory: [Double] {
        manager.historicalData.diskWriteHistory.array
    }

    private var usageColor: Color {
        switch usagePercentage {
        case 0..<70: return .green
        case 70..<90: return .orange
        default: return .red
        }
    }

    // MARK: - Helper Methods

    private func formatBytes(_ bytes: UInt64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .binary
        formatter.allowedUnits = [.useGB, .useTB]
        return formatter.string(fromByteCount: Int64(bytes))
    }

    private func formatSpeed(_ bytesPerSecond: Double) -> String {
        let kb = bytesPerSecond / 1024
        let mb = kb / 1024
        let gb = mb / 1024

        if gb >= 1 {
            return String(format: "%.2f GB/s", gb)
        } else if mb >= 1 {
            return String(format: "%.2f MB/s", mb)
        } else if kb >= 1 {
            return String(format: "%.2f KB/s", kb)
        } else {
            return String(format: "%.0f B/s", bytesPerSecond)
        }
    }
}
