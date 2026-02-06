//
//  AlertSettingsView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

struct AlertSettingsView: View {
    @StateObject private var settings = AppSettings.shared

    var body: some View {
        Form {
            Section {
                Toggle("Enable Alerts", isOn: $settings.enableAlerts)
                    .font(.headline)

                if settings.enableAlerts {
                    Text("Receive notifications when thresholds are exceeded.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 8)
                }
            }

            if settings.enableAlerts {
                Section {
                    VStack(alignment: .leading, spacing: 16) {
                        // CPU Alert
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("CPU Usage:")
                                    .frame(width: 120, alignment: .leading)

                                Slider(
                                    value: $settings.cpuAlertThreshold,
                                    in: 50...100,
                                    step: 5
                                )
                                .frame(width: 180)

                                Text("\(Int(settings.cpuAlertThreshold))%")
                                    .frame(width: 50, alignment: .trailing)
                                    .monospacedDigit()
                            }

                            Text("Alert when CPU usage exceeds this threshold.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Divider()

                        // Memory Alert
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Memory Usage:")
                                    .frame(width: 120, alignment: .leading)

                                Slider(
                                    value: $settings.memoryAlertThreshold,
                                    in: 70...100,
                                    step: 5
                                )
                                .frame(width: 180)

                                Text("\(Int(settings.memoryAlertThreshold))%")
                                    .frame(width: 50, alignment: .trailing)
                                    .monospacedDigit()
                            }

                            Text("Alert when memory usage exceeds this threshold.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Divider()

                        // Temperature Alert
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Temperature:")
                                    .frame(width: 120, alignment: .leading)

                                Slider(
                                    value: $settings.temperatureAlertThreshold,
                                    in: 70...100,
                                    step: 5
                                )
                                .frame(width: 180)

                                Text("\(Int(settings.temperatureAlertThreshold))°C")
                                    .frame(width: 50, alignment: .trailing)
                                    .monospacedDigit()
                            }

                            Text("Alert when temperature exceeds this threshold.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("Alert Thresholds")
                        .font(.headline)
                }

                Section {
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)

                        Text("Alerts appear as system notifications. You'll be notified once per threshold breach.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}
