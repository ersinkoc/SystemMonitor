//
//  MenuBarSettingsView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

struct MenuBarSettingsView: View {
    @StateObject private var settings = AppSettings.shared

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Choose which metrics to display in the menu bar:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Toggle("Show CPU usage", isOn: $settings.showCPUInMenuBar)

                    Toggle("Show Memory usage", isOn: $settings.showMemoryInMenuBar)

                    Toggle("Show Network activity", isOn: $settings.showNetworkInMenuBar)

                    Divider()

                    // Icon Style
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Menu Bar Icon Style:")
                            .font(.subheadline)

                        Picker("Icon Style", selection: $settings.menuBarIconStyle) {
                            Text("Percentage (75%)").tag("percentage")
                            Text("Icon Only").tag("icon")
                            Text("Graph").tag("graph")
                        }
                        .pickerStyle(.radioGroup)

                        Text("How the menu bar icon displays information.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            } header: {
                Text("Menu Bar Display")
                    .font(.headline)
            }

            Section {
                HStack(spacing: 8) {
                    Image(systemName: "info.circle")
                        .foregroundColor(.blue)

                    Text("Changes take effect immediately.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
    }
}
