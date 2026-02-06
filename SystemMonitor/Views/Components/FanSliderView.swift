//
//  FanSliderView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

/// Fan speed control slider with safety warnings
struct FanSliderView: View {
    let fan: FanInfo
    @State private var targetSpeed: Double
    @State private var isManual: Bool = false
    @State private var showWarning: Bool = false

    private let fanController = FanController()

    init(fan: FanInfo) {
        self.fan = fan
        self._targetSpeed = State(initialValue: Double(fan.currentSpeed))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(fan.name)
                    .font(.headline)

                Spacer()

                Toggle("Manual", isOn: $isManual)
                    .toggleStyle(.switch)
                    .onChange(of: isManual) { _, newValue in
                        if newValue {
                            showWarning = true
                        } else {
                            restoreAutomatic()
                        }
                    }
            }

            if isManual {
                VStack(spacing: 4) {
                    HStack {
                        Text("Target Speed:")
                            .font(.subheadline)
                        Spacer()
                        Text("\(Int(targetSpeed)) RPM")
                            .font(.subheadline.monospacedDigit())
                            .foregroundColor(.orange)
                    }

                    Slider(
                        value: $targetSpeed,
                        in: Double(fan.minSpeed)...Double(fan.maxSpeed),
                        step: 100
                    )
                    .tint(.orange)
                    .onChange(of: targetSpeed) { _, newValue in
                        setSpeed(Int(newValue))
                    }

                    HStack {
                        Text("\(fan.minSpeed) RPM")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(fan.maxSpeed) RPM")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }

            // Current speed (read-only)
            HStack {
                Text("Current Speed:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(fan.currentSpeed) RPM (\(String(format: "%.0f%%", fan.speedPercentage)))")
                    .font(.subheadline.monospacedDigit())
            }

            ProgressView(value: fan.speedPercentage / 100.0)
                .tint(isManual ? .orange : .blue)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
        .alert("⚠️ Warning: Manual Fan Control", isPresented: $showWarning) {
            Button("Cancel", role: .cancel) {
                isManual = false
            }
            Button("I Understand", role: .destructive) {
                // User acknowledged the warning
            }
        } message: {
            Text("Manual fan control can damage your hardware if used incorrectly. Only adjust fan speeds if you know what you're doing. The system will restore automatic control when you quit the app.")
        }
    }

    private func setSpeed(_ speed: Int) {
        Task {
            _ = await fanController.setManualSpeed(index: fan.id, speed: speed)
        }
    }

    private func restoreAutomatic() {
        Task {
            _ = await fanController.setAutomatic(index: fan.id)
        }
    }
}
