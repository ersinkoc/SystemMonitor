//
//  GeneralSettingsView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

struct GeneralSettingsView: View {
    @StateObject private var settings = AppSettings.shared

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 16) {
                    // Update Interval
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Update Interval:")
                                .frame(width: 140, alignment: .leading)

                            Slider(value: $settings.updateInterval, in: 0.5...5.0, step: 0.5)
                                .frame(width: 200)

                            Text(String(format: "%.1f sec", settings.updateInterval))
                                .frame(width: 60, alignment: .trailing)
                                .monospacedDigit()
                        }

                        Text("How often to update system metrics. Lower values use more CPU.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Divider()

                    // Launch at Login
                    Toggle("Launch at login", isOn: $settings.launchAtLogin)

                    Text("Automatically start System Monitor when you log in.")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Divider()

                    // Show in Dock
                    Toggle("Show in Dock", isOn: $settings.showInDock)

                    Text("Display app icon in Dock. Requires restart to take effect.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } header: {
                Text("General Settings")
                    .font(.headline)
            }

            Section {
                HStack {
                    Spacer()

                    Button("Reset to Defaults") {
                        settings.resetToDefaults()
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .formStyle(.grouped)
    }
}
