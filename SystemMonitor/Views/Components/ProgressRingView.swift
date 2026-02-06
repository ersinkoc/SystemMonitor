//
//  ProgressRingView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

/// Circular progress ring component
struct ProgressRingView: View {
    let value: Double // 0-1
    let color: Color
    let lineWidth: CGFloat
    let showPercentage: Bool

    init(
        value: Double,
        color: Color = .blue,
        lineWidth: CGFloat = 10,
        showPercentage: Bool = true
    ) {
        self.value = min(max(value, 0), 1) // Clamp to 0-1
        self.color = color
        self.lineWidth = lineWidth
        self.showPercentage = showPercentage
    }

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: lineWidth)

            // Progress ring
            Circle()
                .trim(from: 0, to: value)
                .stroke(
                    color,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.5), value: value)

            // Percentage text
            if showPercentage {
                Text(String(format: "%.0f%%", value * 100))
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(color)
            }
        }
    }
}

/// Progress ring with label
struct LabeledProgressRing: View {
    let title: String
    let value: Double
    let color: Color
    let size: CGFloat

    var body: some View {
        VStack(spacing: 8) {
            ProgressRingView(value: value, color: color, lineWidth: size / 10)
                .frame(width: size, height: size)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}
