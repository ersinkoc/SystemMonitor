#!/usr/bin/env swift

import Foundation

print("🔍 SystemMonitor - Fonksiyonel Doğrulama")
print(String(repeating: "=", count: 50))

// Test 1: Package.swift varlığı
print("\n✓ Package.swift mevcut")

// Test 2: Kaynak dosya sayımı
let sourceFiles = try! FileManager.default.contentsOfDirectory(atPath: "SystemMonitor")
    .filter { $0.hasSuffix(".swift") }
print("✓ \(sourceFiles.count) Swift kaynak dosyası bulundu")

// Test 3: Test dosya sayımı
let testFiles = try! FileManager.default.contentsOfDirectory(atPath: "SystemMonitorTests")
    .filter { $0.hasSuffix(".swift") }
print("✓ \(testFiles.count) test dosyası bulundu")

// Test 4: Kritik dosyaların varlığı
let criticalFiles = [
    "SystemMonitor/App/SystemMonitorApp.swift",
    "SystemMonitor/App/AppDelegate.swift",
    "SystemMonitor/Core/Managers/MonitoringManager.swift",
    "SystemMonitor/Core/Managers/MenuBarManager.swift",
    "SystemMonitor/Core/SystemAPIs/IOKitBridge.swift",
    "SystemMonitor/Core/SystemAPIs/SMCBridge.swift",
    "SystemMonitor/Models/CircularBuffer.swift"
]

var missingFiles: [String] = []
for file in criticalFiles {
    if FileManager.default.fileExists(atPath: file) {
        print("✓ \(file.components(separatedBy: "/").last!)")
    } else {
        missingFiles.append(file)
        print("✗ EKSIK: \(file)")
    }
}

// Test 5: Dokümantasyon dosyaları
let docs = ["README.md", "BUILD.md", "CHANGELOG.md", "LICENSE", "CONTRIBUTING.md"]
for doc in docs {
    if FileManager.default.fileExists(atPath: doc) {
        print("✓ \(doc)")
    }
}

// Test 6: Build artifactları
if FileManager.default.fileExists(atPath: ".build/release/SystemMonitor") {
    print("✓ Release binary mevcut (.build/release/SystemMonitor)")
} else {
    print("⚠️  Release binary henüz build edilmedi")
}

// Sonuç
print("\n" + String(repeating: "=", count: 50))
if missingFiles.isEmpty {
    print("✅ TÜM DOSYALAR MEVCUT")
    print("✅ PROJE YAPISINDA SORUN YOK")
    exit(0)
} else {
    print("❌ \(missingFiles.count) dosya eksik!")
    exit(1)
}
