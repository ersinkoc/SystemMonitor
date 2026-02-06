//
//  DataExporter.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation
import AppKit
import os.log

/// Exports system metrics data to CSV format
@MainActor
class DataExporter {

    /// Export historical data to CSV file
    static func exportToCSV(historicalData: HistoricalData) -> URL? {
        var csvString = "Timestamp,CPU (%),GPU (%),Memory (MB),Disk Read (MB/s),Disk Write (MB/s),Network Download (MB/s),Network Upload (MB/s)\n"

        let cpuData = historicalData.cpuHistory.array
        let gpuData = historicalData.gpuHistory.array
        let memoryData = historicalData.memoryHistory.array
        let diskReadData = historicalData.diskReadHistory.array
        let diskWriteData = historicalData.diskWriteHistory.array
        let networkDownloadData = historicalData.networkDownloadHistory.array
        let networkUploadData = historicalData.networkUploadHistory.array

        let count = cpuData.count
        let now = Date()

        for i in 0..<count {
            let timestamp = now.addingTimeInterval(-Double(count - i))
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

            let cpu = i < cpuData.count ? cpuData[i] : 0
            let gpu = i < gpuData.count ? gpuData[i] : 0
            let memory = i < memoryData.count ? Double(memoryData[i]) / 1_048_576 : 0 // Convert to MB
            let diskRead = i < diskReadData.count ? diskReadData[i] / 1_048_576 : 0 // Convert to MB/s
            let diskWrite = i < diskWriteData.count ? diskWriteData[i] / 1_048_576 : 0
            let netDown = i < networkDownloadData.count ? networkDownloadData[i] / 1_048_576 : 0
            let netUp = i < networkUploadData.count ? networkUploadData[i] / 1_048_576 : 0

            let row = String(format: "%@,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f\n",
                           dateFormatter.string(from: timestamp),
                           cpu, gpu, memory, diskRead, diskWrite, netDown, netUp)

            csvString += row
        }

        // Save to temporary file
        let fileName = "SystemMonitor-\(Date().timeIntervalSince1970).csv"
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try csvString.write(to: tempURL, atomically: true, encoding: .utf8)
            return tempURL
        } catch {
            AppLogger.error("Error exporting CSV: \(error.localizedDescription)", category: AppLogger.export)
            return nil
        }
    }

    /// Show save panel and export data
    static func showSavePanel(historicalData: HistoricalData) {
        guard let csvURL = exportToCSV(historicalData: historicalData) else {
            return
        }

        let savePanel = NSSavePanel()
        savePanel.canCreateDirectories = true
        savePanel.showsTagField = false
        savePanel.nameFieldStringValue = "SystemMonitor-Export.csv"
        savePanel.level = .modalPanel
        savePanel.message = "Export system metrics to CSV"
        savePanel.allowedContentTypes = [.commaSeparatedText]

        savePanel.begin { response in
            if response == .OK, let url = savePanel.url {
                do {
                    try FileManager.default.copyItem(at: csvURL, to: url)
                    NSWorkspace.shared.activateFileViewerSelecting([url])
                } catch {
                    AppLogger.error("Error saving file: \(error.localizedDescription)", category: AppLogger.export)
                }
            }

            // Clean up temp file
            try? FileManager.default.removeItem(at: csvURL)
        }
    }
}
