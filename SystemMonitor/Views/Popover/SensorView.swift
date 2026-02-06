//
//  SensorView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

struct SensorView: View {
    @EnvironmentObject var manager: MonitoringManager

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Temperature Overview
                VStack(alignment: .leading, spacing: 8) {
                    Text("Temperature Overview")
                        .font(.headline)

                    HStack(spacing: 24) {
                        // CPU Temperature
                        if let cpuTemp = cpuTemperature {
                            TemperatureGauge(
                                title: "CPU",
                                temperature: cpuTemp,
                                icon: "cpu"
                            )
                        }

                        // GPU Temperature
                        if let gpuTemp = gpuTemperature {
                            TemperatureGauge(
                                title: "GPU",
                                temperature: gpuTemp,
                                icon: "cube.transparent"
                            )
                        }

                        // System Temperature
                        if let sysTemp = systemTemperature {
                            TemperatureGauge(
                                title: "System",
                                temperature: sysTemp,
                                icon: "thermometer"
                            )
                        }
                    }
                    .frame(maxWidth: .infinity)

                    // Temperature Status
                    HStack {
                        Circle()
                            .fill(temperatureStatusColor)
                            .frame(width: 12, height: 12)

                        Text("Status: \(temperatureStatus.rawValue)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        if let maxTemp = maxTemperature {
                            Spacer()
                            Text("Max: \(String(format: "%.1f°C", maxTemp))")
                                .font(.subheadline.monospacedDigit())
                                .foregroundColor(temperatureStatusColor)
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Power Usage
                if let power = powerUsage {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Power Consumption")
                            .font(.headline)

                        HStack {
                            Image(systemName: "bolt.fill")
                                .foregroundColor(.yellow)
                                .font(.title)

                            Text(String(format: "%.1f W", power))
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)

                            Spacer()
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                }

                // Fans
                if !fanSpeeds.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Fan Control")
                                .font(.headline)

                            Spacer()

                            Button("Reset All to Auto") {
                                resetAllFans()
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }

                        ForEach(fanSpeeds) { fan in
                            FanSliderView(fan: fan)
                        }
                    }
                }

                // Safety Warning
                if !fanSpeeds.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)

                        Text("Manual fan control is for advanced users only. Incorrect settings can damage your Mac.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(8)
                }

                // Sensor Info
                VStack(alignment: .leading, spacing: 8) {
                    Text("Sensor Information")
                        .font(.headline)

                    Text("Temperatures are read from SMC (System Management Controller)")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if cpuTemperature == nil && gpuTemperature == nil {
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle")
                                .foregroundColor(.blue)

                            Text("Temperature sensors unavailable. This may require disabling App Sandbox in development.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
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

    private var cpuTemperature: Double? {
        manager.currentMetrics?.sensors.cpuTemperature
    }

    private var gpuTemperature: Double? {
        manager.currentMetrics?.sensors.gpuTemperature
    }

    private var systemTemperature: Double? {
        manager.currentMetrics?.sensors.systemTemperature
    }

    private var maxTemperature: Double? {
        manager.currentMetrics?.sensors.maxTemperature
    }

    private var temperatureStatus: TemperatureStatus {
        manager.currentMetrics?.sensors.temperatureStatus ?? .unknown
    }

    private var temperatureStatusColor: Color {
        switch temperatureStatus {
        case .unknown: return .gray
        case .cool: return .blue
        case .warm: return .green
        case .hot: return .orange
        case .critical: return .red
        }
    }

    private var fanSpeeds: [FanInfo] {
        manager.currentMetrics?.sensors.fanSpeeds ?? []
    }

    private var powerUsage: Double? {
        manager.currentMetrics?.sensors.powerUsage
    }

    // MARK: - Actions

    private func resetAllFans() {
        Task {
            let controller = FanController()
            await controller.restoreAllToAutomatic()
        }
    }
}

// MARK: - Temperature Gauge

struct TemperatureGauge: View {
    let title: String
    let temperature: Double
    let icon: String

    var temperatureColor: Color {
        switch temperature {
        case ..<60: return .blue
        case 60..<80: return .green
        case 80..<95: return .orange
        default: return .red
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(temperatureColor)

            Text(String(format: "%.1f°C", temperature))
                .font(.title.bold())
                .foregroundColor(temperatureColor)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
