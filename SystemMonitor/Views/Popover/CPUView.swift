//
//  CPUView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

struct CPUView: View {
    @EnvironmentObject var manager: MonitoringManager

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Overall Usage Card
                VStack(alignment: .leading, spacing: 8) {
                    Text("CPU Usage")
                        .font(.headline)

                    HStack {
                        Text(String(format: "%.1f%%", currentUsage))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(usageColor)

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            MetricRow(label: "User", value: String(format: "%.1f%%", userTime))
                            MetricRow(label: "System", value: String(format: "%.1f%%", systemTime))
                            MetricRow(label: "Idle", value: String(format: "%.1f%%", idleTime))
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
                        data: manager.historicalData.cpuHistory.array,
                        color: usageColor
                    )
                    .frame(height: 120)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // System Info
                VStack(alignment: .leading, spacing: 8) {
                    Text("System Info")
                        .font(.headline)

                    MetricRow(label: "Frequency", value: String(format: "%.0f MHz", frequency))
                    MetricRow(label: "Cores", value: "\(IOKitBridge.getCoreCount())")
                    MetricRow(label: "Architecture", value: IOKitBridge.isAppleSilicon() ? "Apple Silicon" : "Intel")
                    MetricRow(label: "Thermal State", value: thermalState)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Per-Core Usage (if available)
                if !perCoreUsage.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Per-Core Usage")
                            .font(.headline)

                        ForEach(Array(perCoreUsage.enumerated()), id: \.offset) { index, usage in
                            HStack {
                                Text("Core \(index)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                Spacer()

                                ProgressView(value: usage / 100.0)
                                    .frame(width: 150)

                                Text(String(format: "%.1f%%", usage))
                                    .font(.subheadline.monospacedDigit())
                                    .frame(width: 50, alignment: .trailing)
                            }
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

    private var currentUsage: Double {
        manager.currentMetrics?.cpu.usage ?? 0
    }

    private var userTime: Double {
        manager.currentMetrics?.cpu.userTime ?? 0
    }

    private var systemTime: Double {
        manager.currentMetrics?.cpu.systemTime ?? 0
    }

    private var idleTime: Double {
        manager.currentMetrics?.cpu.idleTime ?? 100
    }

    private var frequency: Double {
        manager.currentMetrics?.cpu.frequency ?? 0
    }

    private var thermalState: String {
        manager.currentMetrics?.cpu.thermalState.rawValue.capitalized ?? "Unknown"
    }

    private var perCoreUsage: [Double] {
        manager.currentMetrics?.cpu.perCoreUsage ?? []
    }

    private var usageColor: Color {
        switch currentUsage {
        case 0..<50: return .green
        case 50..<80: return .orange
        default: return .red
        }
    }
}

// MARK: - Helper Views

struct MetricRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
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
