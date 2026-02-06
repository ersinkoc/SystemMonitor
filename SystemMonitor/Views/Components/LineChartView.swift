//
//  LineChartView.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import SwiftUI

/// Reusable line chart component for displaying time-series data
struct LineChartView: View {
    let data: [Double]
    let color: Color
    let showGradient: Bool

    init(data: [Double], color: Color = .blue, showGradient: Bool = true) {
        self.data = data
        self.color = color
        self.showGradient = showGradient
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                if showGradient {
                    // Gradient fill
                    gradientPath(in: geometry.size)
                        .fill(
                            LinearGradient(
                                colors: [color.opacity(0.3), color.opacity(0.05)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }

                // Line stroke
                linePath(in: geometry.size)
                    .stroke(color, lineWidth: 2)
            }
        }
    }

    private func linePath(in size: CGSize) -> Path {
        Path { path in
            guard !data.isEmpty else { return }

            let maxValue = data.max() ?? 100
            let minValue = data.min() ?? 0
            let range = max(maxValue - minValue, 1)

            let xStep = size.width / CGFloat(max(data.count - 1, 1))

            for (index, value) in data.enumerated() {
                let x = CGFloat(index) * xStep
                let normalizedValue = (value - minValue) / range
                let y = size.height - (CGFloat(normalizedValue) * size.height)

                if index == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
        }
    }

    private func gradientPath(in size: CGSize) -> Path {
        var path = linePath(in: size)
        path.addLine(to: CGPoint(x: size.width, y: size.height))
        path.addLine(to: CGPoint(x: 0, y: size.height))
        path.closeSubpath()
        return path
    }
}
