//
//  PopoverContentView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

struct PopoverContentView: View {
    @EnvironmentObject var manager: MonitoringManager
    @State private var selectedTab: MonitorTab = .cpu
    @State private var showingSettings = false

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("System Monitor")
                    .font(.headline)

                Spacer()

                // Status indicator
                Circle()
                    .fill(manager.isMonitoring ? Color.green : Color.gray)
                    .frame(width: 8, height: 8)

                Text(manager.isMonitoring ? "Active" : "Inactive")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()

            Divider()

            // Tab Picker
            Picker("", selection: $selectedTab) {
                ForEach(MonitorTab.allCases, id: \.self) { tab in
                    Label(tab.rawValue, systemImage: tab.icon)
                        .tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .labelsHidden()

            Divider()

            // Tab Content
            Group {
                switch selectedTab {
                case .cpu:
                    CPUView()
                case .gpu:
                    GPUView()
                case .memory:
                    MemoryView()
                case .disk:
                    DiskView()
                case .network:
                    NetworkView()
                case .sensors:
                    SensorView()
                }
            }

            Divider()

            // Footer
            HStack {
                Text("Updated: \(formattedTimestamp)")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                Button("Export") {
                    DataExporter.showSavePanel(historicalData: manager.historicalData)
                }
                .buttonStyle(.bordered)
                .help("Export metrics to CSV")

                Button("Settings") {
                    openSettings()
                }
                .buttonStyle(.bordered)

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.bordered)
            }
            .padding()
        }
        .frame(width: 400, height: 650)
        .sheet(isPresented: $showingSettings) {
            SettingsWindow()
        }
    }

    private var formattedTimestamp: String {
        guard let timestamp = manager.currentMetrics?.timestamp else {
            return "Never"
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: timestamp)
    }

    private func openSettings() {
        showingSettings = true
    }
}

// MARK: - Monitor Tab

enum MonitorTab: String, CaseIterable {
    case cpu = "CPU"
    case gpu = "GPU"
    case memory = "Memory"
    case disk = "Disk"
    case network = "Network"
    case sensors = "Sensors"

    var icon: String {
        switch self {
        case .cpu: return "cpu"
        case .gpu: return "cube.transparent"
        case .memory: return "memorychip"
        case .disk: return "internaldrive"
        case .network: return "network"
        case .sensors: return "thermometer"
        }
    }
}
