//
//  NetworkView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

struct NetworkView: View {
    @EnvironmentObject var manager: MonitoringManager

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Current Speed Card
                VStack(alignment: .leading, spacing: 8) {
                    Text("Network Activity")
                        .font(.headline)

                    HStack(spacing: 24) {
                        // Download
                        VStack(alignment: .leading) {
                            HStack {
                                Image(systemName: "arrow.down.circle.fill")
                                    .foregroundColor(.blue)
                                Text("Download")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }

                            Text(downloadSpeed)
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(.blue)
                        }

                        Spacer()

                        // Upload
                        VStack(alignment: .trailing) {
                            HStack {
                                Text("Upload")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Image(systemName: "arrow.up.circle.fill")
                                    .foregroundColor(.orange)
                            }

                            Text(uploadSpeed)
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(.orange)
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Download History Chart
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "arrow.down")
                            .foregroundColor(.blue)
                        Text("Download History (5 min)")
                            .font(.headline)
                    }

                    LineChartView(
                        data: downloadHistory,
                        color: .blue
                    )
                    .frame(height: 100)

                    Text("Peak: \(formatSpeed(downloadHistory.max() ?? 0))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Upload History Chart
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "arrow.up")
                            .foregroundColor(.orange)
                        Text("Upload History (5 min)")
                            .font(.headline)
                    }

                    LineChartView(
                        data: uploadHistory,
                        color: .orange
                    )
                    .frame(height: 100)

                    Text("Peak: \(formatSpeed(uploadHistory.max() ?? 0))")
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
                            Text("Downloaded")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text(formatBytes(bytesIn))
                                .font(.title3.monospacedDigit())
                                .foregroundColor(.blue)
                        }

                        Spacer()

                        VStack(alignment: .trailing) {
                            Text("Uploaded")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text(formatBytes(bytesOut))
                                .font(.title3.monospacedDigit())
                                .foregroundColor(.orange)
                        }
                    }

                    Divider()

                    HStack {
                        Text("Total")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(formatBytes(bytesIn + bytesOut))
                            .font(.title3.monospacedDigit())
                            .foregroundColor(.primary)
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

    private var downloadSpeed: String {
        manager.currentMetrics?.network.downloadSpeedFormatted ?? "0 B/s"
    }

    private var uploadSpeed: String {
        manager.currentMetrics?.network.uploadSpeedFormatted ?? "0 B/s"
    }

    private var bytesIn: UInt64 {
        manager.currentMetrics?.network.bytesIn ?? 0
    }

    private var bytesOut: UInt64 {
        manager.currentMetrics?.network.bytesOut ?? 0
    }

    private var downloadHistory: [Double] {
        manager.historicalData.networkDownloadHistory.array
    }

    private var uploadHistory: [Double] {
        manager.historicalData.networkUploadHistory.array
    }

    // MARK: - Helper Methods

    private func formatBytes(_ bytes: UInt64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .binary
        formatter.allowedUnits = [.useGB, .useMB, .useKB]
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
