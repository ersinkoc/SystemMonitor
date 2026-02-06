//
//  NotificationManager.swift
//  SystemMonitor
//
//  Created by Claude on 2026-02-06.
//

import Foundation
import UserNotifications
import os.log

/// Manages system notifications for threshold alerts
@MainActor
class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()

    private var lastCPUAlert: Date?
    private var lastMemoryAlert: Date?
    private var lastTemperatureAlert: Date?

    private let alertCooldown: TimeInterval = 300 // 5 minutes between same alerts

    private override init() {
        super.init()
        setupNotificationCenter()
        Task {
            await requestAuthorization()
        }
    }
    
    /// Setup notification center delegate
    private func setupNotificationCenter() {
        UNUserNotificationCenter.current().delegate = self
    }

    /// Request notification permissions
    func requestAuthorization() async {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            if granted {
                AppLogger.info("Notification authorization granted", category: AppLogger.notifications)
            } else {
                AppLogger.info("Notification authorization denied", category: AppLogger.notifications)
            }
        } catch {
            AppLogger.error("Notification authorization error: \(error.localizedDescription)", category: AppLogger.notifications)
        }
    }

    /// Check metrics and send alerts if thresholds exceeded
    func checkThresholds(metrics: SystemMetrics) {
        let settings = AppSettings.shared

        guard settings.enableAlerts else { return }

        // CPU Alert
        if metrics.cpu.usage > settings.cpuAlertThreshold {
            sendAlert(
                type: .cpu,
                title: "High CPU Usage",
                message: String(format: "CPU usage is %.1f%% (threshold: %.0f%%)", metrics.cpu.usage, settings.cpuAlertThreshold),
                lastAlert: lastCPUAlert
            ) {
                self.lastCPUAlert = Date()
            }
        }

        // Memory Alert
        let memoryUsage = metrics.memory.usagePercentage
        if memoryUsage > settings.memoryAlertThreshold {
            sendAlert(
                type: .memory,
                title: "High Memory Usage",
                message: String(format: "Memory usage is %.1f%% (threshold: %.0f%%)", memoryUsage, settings.memoryAlertThreshold),
                lastAlert: lastMemoryAlert
            ) {
                self.lastMemoryAlert = Date()
            }
        }

        // Temperature Alert
        if let maxTemp = metrics.sensors.maxTemperature,
           maxTemp > settings.temperatureAlertThreshold {
            sendAlert(
                type: .temperature,
                title: "High Temperature",
                message: String(format: "System temperature is %.1f°C (threshold: %.0f°C)", maxTemp, settings.temperatureAlertThreshold),
                lastAlert: lastTemperatureAlert
            ) {
                self.lastTemperatureAlert = Date()
            }
        }
    }

    private func sendAlert(
        type: AlertType,
        title: String,
        message: String,
        lastAlert: Date?,
        onSend: @escaping () -> Void
    ) {
        // Check cooldown
        if let last = lastAlert,
           Date().timeIntervalSince(last) < alertCooldown {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = message
        content.sound = .default
        content.categoryIdentifier = "SYSTEM_MONITOR_ALERT"

        let request = UNNotificationRequest(
            identifier: type.rawValue,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                AppLogger.error("Failed to send notification: \(error.localizedDescription)", category: AppLogger.notifications)
            }
            // Update last alert time regardless of success/failure to prevent spam
            onSend()
        }
    }

    enum AlertType: String {
        case cpu = "cpu-alert"
        case memory = "memory-alert"
        case temperature = "temperature-alert"
    }
}
// MARK: - UNUserNotificationCenterDelegate

extension NotificationManager: UNUserNotificationCenterDelegate {
    /// Handle notification presentation while app is in foreground
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }
    
    /// Handle user interaction with notification
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        // Handle notification tap if needed
        let identifier = response.notification.request.identifier
        AppLogger.info("User tapped notification: \(identifier)", category: AppLogger.notifications)
        completionHandler()
    }
}

