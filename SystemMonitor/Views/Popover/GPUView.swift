//
//  GPUView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

struct GPUView: View {
    @EnvironmentObject var manager: MonitoringManager

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Overall Usage Card
                VStack(alignment: .leading, spacing: 8) {
                    Text("GPU Usage")
                        .font(.headline)

                    HStack {
                        Text(String(format: "%.1f%%", usage))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(usageColor)

                        Spacer()

                        ProgressRingView(
                            value: usage / 100.0,
                            color: usageColor,
                            lineWidth: 12
                        )
                        .frame(width: 80, height: 80)
                    }

                    Text(gpuName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Chart
                VStack(alignment: .leading, spacing: 8) {
                    Text("History (5 min)")
                        .font(.headline)

                    LineChartView(
                        data: manager.historicalData.gpuHistory.array,
                        color: usageColor
                    )
                    .frame(height: 120)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Utilization Breakdown (Apple Silicon)
                if isAppleSilicon {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Utilization Breakdown")
                            .font(.headline)

                        HStack(spacing: 16) {
                            LabeledProgressRing(
                                title: "Device",
                                value: deviceUtilization / 100.0,
                                color: .blue,
                                size: 70
                            )

                            LabeledProgressRing(
                                title: "Renderer",
                                value: rendererUtilization / 100.0,
                                color: .purple,
                                size: 70
                            )

                            LabeledProgressRing(
                                title: "Tiler",
                                value: tilerUtilization / 100.0,
                                color: .orange,
                                size: 70
                            )
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                }

                // Memory Info
                if allocatedMemory > 0 {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("GPU Memory")
                            .font(.headline)

                        HStack {
                            VStack(alignment: .leading) {
                                Text(formatBytes(inUseMemory))
                                    .font(.title2.bold())
                                    .foregroundColor(.primary)

                                Text("of \(formatBytes(allocatedMemory))")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            ProgressRingView(
                                value: memoryUsagePercentage / 100.0,
                                color: .cyan,
                                lineWidth: 10
                            )
                            .frame(width: 70, height: 70)
                        }

                        if allocatedMemory > 0 {
                            ProgressView(value: Double(inUseMemory) / Double(allocatedMemory))
                                .tint(.cyan)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                }

                // GPU Info
                VStack(alignment: .leading, spacing: 8) {
                    Text("GPU Information")
                        .font(.headline)

                    MetricRow(label: "Model", value: gpuName)
                    MetricRow(label: "Architecture", value: isAppleSilicon ? "Apple Silicon" : "Discrete")

                    if isAppleSilicon {
                        Text("Integrated unified memory architecture")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
            }
            .padding()
        }
    }

    // MARK: - Computed Properties

    private var usage: Double {
        manager.currentMetrics?.gpu.usage ?? 0
    }

    private var deviceUtilization: Double {
        manager.currentMetrics?.gpu.deviceUtilization ?? 0
    }

    private var rendererUtilization: Double {
        manager.currentMetrics?.gpu.rendererUtilization ?? 0
    }

    private var tilerUtilization: Double {
        manager.currentMetrics?.gpu.tilerUtilization ?? 0
    }

    private var allocatedMemory: UInt64 {
        manager.currentMetrics?.gpu.allocatedMemory ?? 0
    }

    private var inUseMemory: UInt64 {
        manager.currentMetrics?.gpu.inUseMemory ?? 0
    }

    private var memoryUsagePercentage: Double {
        manager.currentMetrics?.gpu.memoryUsagePercentage ?? 0
    }

    private var gpuName: String {
        manager.currentMetrics?.gpu.name ?? "Unknown GPU"
    }

    private var isAppleSilicon: Bool {
        manager.currentMetrics?.gpu.isAppleSilicon ?? false
    }

    private var usageColor: Color {
        switch usage {
        case 0..<50: return .green
        case 50..<80: return .orange
        default: return .red
        }
    }

    // MARK: - Helper Methods

    private func formatBytes(_ bytes: UInt64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .memory
        formatter.allowedUnits = [.useGB, .useMB]
        return formatter.string(fromByteCount: Int64(bytes))
    }
}
