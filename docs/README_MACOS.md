# Running on macOS (`ff_overseas_student`)

This guide covers building and running the **FF Overseas Student Portal** natively on **macOS Desktop** (`macOS 12.0+`), **iOS Simulator / Physical iPhone** (`iOS 15.0+`), and **Android** from a Mac host (Apple Silicon & Intel).

---

## 1. Prerequisites

1. **Xcode** (from the Mac App Store):
   - Required for both **macOS** and **iOS** builds.
   - After installing Xcode, configure the command-line tools and accept the license:
     ```bash
     sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
     sudo xcodebuild -runFirstLaunch
     sudo xcodebuild -license accept
     ```
2. **CocoaPods** (required for iOS/macOS Flutter plugins):
   ```bash
   brew install cocoapods
   # or
   sudo gem install cocoapods
   ```
3. **Flutter SDK (`>= 3.24.0`, Dart `^3.5.0`)**:
   - Install via [https://docs.flutter.dev/get-started/install/macos](https://docs.flutter.dev/get-started/install/macos) (choose the Apple Silicon or Intel archive matching your Mac).
   - Add `flutter/bin` to your `~/.zshrc`.

Verify your environment:

```bash
flutter doctor -v
```

---

## 2. Clone & Install Dependencies

```bash
git clone https://github.com/Richardfeynman-21/FF_Overseas_Studen_app.git
cd FF_Overseas_Studen_app
flutter pub get
```

---

## 3. Run on macOS Desktop

Configured deployment target in `macos/Runner.xcodeproj/project.pbxproj`: **`MACOSX_DEPLOYMENT_TARGET = 12.0`**.

```bash
# List available devices (look for "macos (desktop)")
flutter devices

# Run in debug mode with hot reload
flutter run -d macos
```

### Build a Release App (macOS)

```bash
flutter build macos --release
```

The built `.app` bundle will be generated at:

```text
build/macos/Build/Products/Release/ff_overseas_student.app
```

---

## 4. Run on iOS Simulator or iPhone

Configured deployment target in `ios/Runner.xcodeproj/project.pbxproj`: **`IPHONEOS_DEPLOYMENT_TARGET = 15.0`**.

### iOS Simulator

```bash
# Open the iOS Simulator
open -a Simulator

# Verify simulator appears in Flutter devices
flutter devices

# Run on the active simulator
flutter run -d ios
```

### Physical iOS Device

1. Open `ios/Runner.xcworkspace` in Xcode.
2. Select the `Runner` target -> **Signing & Capabilities** -> select your Apple **Team** and ensure a unique Bundle Identifier if needed.
3. Connect your iPhone via USB (trust the computer and enable Developer Mode under **Settings -> Privacy & Security -> Developer Mode** on iOS 16+).
4. Run:
   ```bash
   flutter run -d <device-id>
   ```

---

## 5. Run on Web or Android (macOS Host)

```bash
# Web
flutter run -d chrome

# Android (with Android Studio + JDK 17 installed)
flutter run -d android
```

---

## 6. macOS & iOS-Specific Notes & Troubleshooting

- **CocoaPods / `Generated.xcconfig` missing**:
  `ios/Flutter/Generated.xcconfig` and `macos/Flutter/ephemeral/` are gitignored and generated automatically on build. Run:
  ```bash
  flutter pub get
  cd ios && pod install --repo-update && cd ..
  ```
  (and similarly `cd macos && pod install --repo-update && cd ..` if macOS CocoaPods fail).
- **Apple Silicon (M1/M2/M3/M4) CocoaPods / Ruby issues**:
  Prefer installing CocoaPods via Homebrew (`brew install cocoapods`) rather than the system Ruby to avoid `ffi` architecture errors.
- **Keychain entitlements (`flutter_secure_storage`)**:
  `macos/Runner/DebugProfile.entitlements` and `macos/Runner/Release.entitlements` are already included in the repository. On local debug builds, macOS may prompt once for Keychain access.
- **Clean rebuild after Xcode / Flutter upgrades**:
  ```bash
  flutter clean
  flutter pub get
  flutter run -d macos
  ```
