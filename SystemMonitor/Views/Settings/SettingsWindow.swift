//
//  SettingsWindow.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

struct SettingsWindow: View {
    @StateObject private var settings = AppSettings.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // Header with close button
            HStack {
                Text("Settings")
                    .font(.title2)
                    .fontWeight(.semibold)

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .help("Close Settings")
            }
            .padding()

            Divider()

            TabView {
                GeneralSettingsView()
                    .tabItem {
                        Label("General", systemImage: "gearshape")
                    }

                MenuBarSettingsView()
                    .tabItem {
                        Label("Menu Bar", systemImage: "menubar.rectangle")
                    }

                AlertSettingsView()
                    .tabItem {
                        Label("Alerts", systemImage: "bell")
                    }
            }
            .padding(20)
        }
        .frame(width: 520, height: 450)
    }
}
