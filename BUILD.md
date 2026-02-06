# Building SystemMonitor

Complete guide to building SystemMonitor from source.

---

## Prerequisites

- **macOS**: 14.0+ (Sonoma or later)
- **Xcode**: 15.0+
- **Swift**: 5.9+
- **Command Line Tools**: Latest version

---

## Quick Build

### Option 1: Xcode (Recommended)

1. **Open Project**:
   ```bash
   cd SystemMonitor
   open SystemMonitor.xcodeproj
   ```

2. **Disable App Sandbox**:
   - Select project in Navigator
   - Go to "Signing & Capabilities"
   - Remove "App Sandbox" capability
   - (Required for temperature/fan features)

3. **Build & Run**:
   - Press `⌘R` or Product → Run
   - App appears in menu bar

### Option 2: Swift Package Manager

1. **Build Release**:
   ```bash
   cd SystemMonitor
   swift build -c release
   ```

2. **Create App Bundle**:
   ```bash
   # Build creates binary at: .build/release/SystemMonitor
   # Bundle structure already exists at: SystemMonitor.app

   # Update bundle with new binary
   cp .build/release/SystemMonitor SystemMonitor.app/Contents/MacOS/SystemMonitor
   ```

3. **Run**:
   ```bash
   open SystemMonitor.app
   ```

---

## Detailed Build Instructions

### 1. Clone Repository

```bash
git clone https://github.com/ersinkoc/SystemMonitor.git
cd SystemMonitor
```

### 2. Project Structure

```
SystemMonitor/
├── SystemMonitor/          # Source code
│   ├── App/
│   ├── Core/
│   ├── Models/
│   └── Views/
├── SystemMonitorTests/     # Unit tests
├── Package.swift           # SPM manifest
├── SystemMonitor.app/      # App bundle (pre-configured)
└── README.md
```

### 3. Dependencies

**None!** SystemMonitor uses only system frameworks:
- `SwiftUI` - UI framework
- `AppKit` - Menu bar integration
- `IOKit` - System metrics
- `Metal` - GPU information
- `UserNotifications` - Alerts

### 4. Build Configuration

#### Debug Build (Development)
```bash
swift build
# Output: .build/debug/SystemMonitor
```

#### Release Build (Production)
```bash
swift build -c release
# Output: .build/release/SystemMonitor
# Optimized, smaller binary
```

### 5. App Bundle

The repository includes a pre-configured `SystemMonitor.app` bundle:

```
SystemMonitor.app/
├── Contents/
│   ├── Info.plist          # App configuration
│   ├── MacOS/
│   │   └── SystemMonitor   # Binary (copy from .build/)
│   └── Resources/
│       └── Assets.car      # App icon (if added)
```

**Info.plist Key Settings:**
```xml
<key>LSUIElement</key>
<true/>  <!-- Hide from Dock -->

<key>NSSystemAdministrationUsageDescription</key>
<string>System Monitor reads system performance metrics.</string>

<key>CFBundleExecutable</key>
<string>SystemMonitor</string>

<key>CFBundleIdentifier</key>
<string>com.systemmonitor.app</string>
```

### 6. Code Signing

#### For Local Use (No Signing)
```bash
# Just build and run
swift build -c release
open SystemMonitor.app
```

#### For Distribution (Requires Apple Developer Account)

1. **Get Certificate**:
   - Join Apple Developer Program ($99/year)
   - Download "Developer ID Application" certificate
   - Install in Keychain

2. **Sign Binary**:
   ```bash
   codesign --force --deep --sign "Developer ID Application: YOUR NAME" \
            --options runtime \
            SystemMonitor.app
   ```

3. **Verify Signature**:
   ```bash
   codesign --verify --verbose SystemMonitor.app
   spctl --assess --verbose SystemMonitor.app
   ```

### 7. Notarization (Optional)

For distribution outside Mac App Store:

1. **Create Archive**:
   ```bash
   ditto -c -k --keepParent SystemMonitor.app SystemMonitor.zip
   ```

2. **Submit for Notarization**:
   ```bash
   xcrun notarytool submit SystemMonitor.zip \
       --apple-id "your@email.com" \
       --password "app-specific-password" \
       --team-id "TEAMID" \
       --wait
   ```

3. **Staple Ticket**:
   ```bash
   xcrun stapler staple SystemMonitor.app
   ```

---

## Common Build Issues

### Issue 1: SMC Access Denied

**Error**: `Temperature/fans not working`

**Solution**:
- Disable App Sandbox in Xcode
- Or run with elevated privileges
- Or add proper entitlements

### Issue 2: Build Warnings

**Warning**: `found 1 file(s) which are unhandled`

**Cause**: `Info.plist` in source directory

**Solution**:
- Harmless warning
- Or add to `.build` exclude list
- Or move to Resources folder

### Issue 3: Module Not Found

**Error**: `No such module 'XCTest'`

**Solution**:
```bash
# Use Xcode's Swift
sudo xcode-select -s /Applications/Xcode.app
swift build
```

### Issue 4: Binary Crashes

**Error**: App crashes immediately

**Cause**: Binary requires app bundle

**Solution**:
- Always run via `open SystemMonitor.app`
- Don't run `.build/release/SystemMonitor` directly

---

## Build Flags

### Optimization Levels

```bash
# Debug (fast compile, no optimization)
swift build

# Release (optimized, longer compile)
swift build -c release

# Release + aggressive optimization
swift build -c release -Xswiftc -O
```

### Conditional Compilation

Define custom flags in `Package.swift`:
```swift
.target(
    name: "SystemMonitor",
    swiftSettings: [
        .define("DISABLE_SENSORS"),  // Disable SMC
        .define("DEBUG_LOGGING")     // Enable debug logs
    ]
)
```

Use in code:
```swift
#if DEBUG_LOGGING
AppLogger.debug("Detailed debug info")
#endif
```

---

## Testing

### Run Unit Tests

```bash
# Command line
swift test

# Xcode
⌘U or Product → Test
```

### Manual Testing

1. **CPU Test**:
   ```bash
   # Max out CPU
   yes > /dev/null &
   # Check SystemMonitor shows 100%
   kill %1
   ```

2. **Memory Test**:
   ```bash
   # Open large file
   open /System/Library/CoreServices/Finder.app
   ```

3. **Network Test**:
   - Open browser
   - Download large file
   - Check upload/download speeds

4. **Stress Test**:
   ```bash
   # Run for 24 hours
   open SystemMonitor.app
   # Monitor with Activity Monitor
   # Check for memory leaks
   ```

---

## Clean Build

### Remove Build Artifacts

```bash
# SPM build cache
rm -rf .build

# Xcode derived data
rm -rf ~/Library/Developer/Xcode/DerivedData/SystemMonitor-*

# Clean rebuild
swift package clean
swift build -c release
```

---

## Development Workflow

### 1. Make Changes
```bash
# Edit source files
vim SystemMonitor/Views/CPUView.swift
```

### 2. Build
```bash
swift build -c release
```

### 3. Update Bundle
```bash
cp .build/release/SystemMonitor SystemMonitor.app/Contents/MacOS/
```

### 4. Test
```bash
open SystemMonitor.app
```

### 5. Verify
- Check functionality
- Monitor CPU/Memory usage
- Look for errors in Console.app

---

## Performance Profiling

### Instruments

1. **Build with Debugging Symbols**:
   ```bash
   swift build -c release -Xswiftc -g
   ```

2. **Launch Instruments**:
   ```bash
   open -a Instruments
   ```

3. **Choose Template**:
   - **Time Profiler**: CPU usage
   - **Allocations**: Memory usage
   - **Leaks**: Memory leaks

4. **Profile App**:
   - Select SystemMonitor.app
   - Record session
   - Analyze results

---

## Distribution

### Create DMG

```bash
# Install create-dmg
brew install create-dmg

# Create DMG
create-dmg \
  --volname "SystemMonitor" \
  --window-pos 200 120 \
  --window-size 600 400 \
  --icon-size 100 \
  --icon "SystemMonitor.app" 175 120 \
  --hide-extension "SystemMonitor.app" \
  --app-drop-link 425 120 \
  "SystemMonitor.dmg" \
  "SystemMonitor.app"
```

### GitHub Release

1. **Tag Version**:
   ```bash
   git tag v1.0.0
   git push origin v1.0.0
   ```

2. **Create Release**:
   - Go to GitHub → Releases → New Release
   - Select tag `v1.0.0`
   - Upload `SystemMonitor.dmg`
   - Write release notes

### Homebrew Cask (Optional)

Create formula:
```ruby
cask "systemmonitor" do
  version "1.0.0"
  sha256 "..."

  url "https://github.com/user/SystemMonitor/releases/download/v#{version}/SystemMonitor.dmg"
  name "SystemMonitor"
  desc "Professional system monitoring for macOS"
  homepage "https://github.com/user/SystemMonitor"

  app "SystemMonitor.app"
end
```

---

## Troubleshooting

### Can't Open App

**Error**: `"SystemMonitor.app" is damaged`

**Solution**:
```bash
xattr -cr SystemMonitor.app
```

### Gatekeeper Issues

**Error**: `"SystemMonitor.app" cannot be opened`

**Solution**:
1. Right-click → Open
2. Click "Open" in dialog
3. Or disable Gatekeeper (not recommended):
   ```bash
   sudo spctl --master-disable
   ```

### Permission Errors

**Error**: `Operation not permitted`

**Solution**:
- Grant Full Disk Access in System Settings
- Security & Privacy → Full Disk Access → Add SystemMonitor

---

## Build Statistics

**Typical Build Times:**
- Debug: ~3 seconds
- Release: ~4 seconds
- Clean Build: ~10 seconds

**Binary Size:**
- Debug: ~2 MB
- Release: ~1.3 MB
- Optimized: ~1.1 MB

**Dependencies:**
- 0 external dependencies
- System frameworks only

---

## Need Help?

- **Documentation**: See [README.md](README.md)
- **Issues**: Check GitHub Issues
- **Build Problems**: Review this guide
- **Questions**: Open a Discussion

---

**Last Updated**: 2026-02-07
**Build Status**: ✅ Stable
