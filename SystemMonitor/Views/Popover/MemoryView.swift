//
//  MemoryView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

struct MemoryView: View {
    @EnvironmentObject var manager: MonitoringManager

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Overall Usage Card
                VStack(alignment: .leading, spacing: 8) {
                    Text("Memory Usage")
                        .font(.headline)

                    HStack {
                        VStack(alignment: .leading) {
                            Text(String(format: "%.1f%%", usagePercentage))
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(usageColor)

                            Text("\(formatBytes(used)) of \(formatBytes(total))")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            MetricRow(label: "Active", value: formatBytes(active))
                            MetricRow(label: "Wired", value: formatBytes(wired))
                            MetricRow(label: "Compressed", value: formatBytes(compressed))
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Chart
                VStack(alignment: .leading, spacing: 8) {
                    Text("History (5 min)")
                        .font(.headline)

                    LineChartView(
                        data: memoryHistoryPercentage,
                        color: usageColor
                    )
                    .frame(height: 120)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Memory Breakdown
                VStack(alignment: .leading, spacing: 8) {
                    Text("Memory Breakdown")
                        .font(.headline)

                    MemoryBar(
                        active: active,
                        wired: wired,
                        compressed: compressed,
                        inactive: inactive,
                        total: total
                    )

                    VStack(spacing: 8) {
                        MemoryLegendRow(color: .blue, label: "Active", value: formatBytes(active))
                        MemoryLegendRow(color: .orange, label: "Wired", value: formatBytes(wired))
                        MemoryLegendRow(color: .purple, label: "Compressed", value: formatBytes(compressed))
                        MemoryLegendRow(color: .gray, label: "Inactive", value: formatBytes(inactive))
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Swap Info
                if swapTotal > 0 {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Swap")
                            .font(.headline)

                        MetricRow(label: "Used", value: formatBytes(swapUsed))
                        MetricRow(label: "Total", value: formatBytes(swapTotal))

                        if swapTotal > 0 {
                            ProgressView(value: Double(swapUsed) / Double(swapTotal))
                                .tint(swapUsed > swapTotal / 2 ? .red : .blue)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                }
            }
            .padding()
        }
    }

    // MARK: - Computed Properties

    private var total: UInt64 {
        manager.currentMetrics?.memory.total ?? 0
    }

    private var used: UInt64 {
        manager.currentMetrics?.memory.used ?? 0
    }

    private var active: UInt64 {
        manager.currentMetrics?.memory.active ?? 0
    }

    private var inactive: UInt64 {
        manager.currentMetrics?.memory.inactive ?? 0
    }

    private var wired: UInt64 {
        manager.currentMetrics?.memory.wired ?? 0
    }

    private var compressed: UInt64 {
        manager.currentMetrics?.memory.compressed ?? 0
    }

    private var swapUsed: UInt64 {
        manager.currentMetrics?.memory.swapUsed ?? 0
    }

    private var swapTotal: UInt64 {
        manager.currentMetrics?.memory.swapTotal ?? 0
    }

    private var usagePercentage: Double {
        manager.currentMetrics?.memory.usagePercentage ?? 0
    }

    private var usageColor: Color {
        switch usagePercentage {
        case 0..<60: return .green
        case 60..<80: return .orange
        default: return .red
        }
    }

    private var memoryHistoryPercentage: [Double] {
        let history = manager.historicalData.memoryHistory.array
        return history.map { total > 0 ? Double($0) / Double(total) * 100.0 : 0 }
    }

    // MARK: - Helper Methods

    private func formatBytes(_ bytes: UInt64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .memory
        formatter.allowedUnits = [.useGB, .useMB]
        return formatter.string(fromByteCount: Int64(bytes))
    }
}

// MARK: - Memory Bar

struct MemoryBar: View {
    let active: UInt64
    let wired: UInt64
    let compressed: UInt64
    let inactive: UInt64
    let total: UInt64

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                Rectangle()
                    .fill(Color.blue)
                    .frame(width: width(for: active, total: total, in: geometry.size.width))

                Rectangle()
                    .fill(Color.orange)
                    .frame(width: width(for: wired, total: total, in: geometry.size.width))

                Rectangle()
                    .fill(Color.purple)
                    .frame(width: width(for: compressed, total: total, in: geometry.size.width))

                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: width(for: inactive, total: total, in: geometry.size.width))
            }
        }
        .frame(height: 20)
        .cornerRadius(4)
    }

    private func width(for value: UInt64, total: UInt64, in totalWidth: CGFloat) -> CGFloat {
        guard total > 0 else { return 0 }
        return CGFloat(Double(value) / Double(total)) * totalWidth
    }
}

struct MemoryLegendRow: View {
    let color: Color
    let label: String
    let value: String

    var body: some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 10, height: 10)

            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)

            Spacer()

            Text(value)
                .font(.subheadline.monospacedDigit())
                .foregroundColor(.primary)
        }
    }
}
