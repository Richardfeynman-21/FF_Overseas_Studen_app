# Running on Windows (`ff_overseas_student`)

This guide covers building and running the **FF Overseas Student Portal** natively on **Windows 10 / Windows 11 (x64)** as well as on an **Android Emulator** from a Windows host.

---

## 1. Prerequisites

1. **Git for Windows**: [https://git-scm.com/download/win](https://git-scm.com/download/win)
2. **Flutter SDK (`>= 3.24.0`, Dart `^3.5.0`)**:
   - Download the Windows stable SDK from [https://docs.flutter.dev/get-started/install/windows](https://docs.flutter.dev/get-started/install/windows)
   - Extract to e.g. `C:\src\flutter` (avoid paths with spaces or elevated permissions like `C:\Program Files\`).
   - Add `C:\src\flutter\bin` to your user **PATH** environment variable.
3. **Visual Studio 2022** (required for Windows native desktop builds — configured in `windows/CMakeLists.txt` with CMake `>= 3.14` and C++17):
   - Install **Visual Studio 2022** (Community, Professional, or Enterprise).
   - In the Visual Studio Installer, select the **"Desktop development with C++"** workload (includes MSVC compiler, Windows 10/11 SDK, and CMake).
4. **Enable Windows Developer Mode** (required by Flutter for plugin symlinks):
   - Open **Settings -> System -> For developers** (or **Privacy & security -> For developers** on Windows 11).
   - Toggle **Developer Mode** to **On**.

Verify your environment in PowerShell or Command Prompt:

```powershell
flutter doctor -v
```

Ensure `[✓] Windows Version`, `[✓] Visual Studio`, and `[✓] Flutter` report no errors.

---

## 2. Clone & Install Dependencies

```powershell
git clone https://github.com/Richardfeynman-21/FF_Overseas_Studen_app.git
cd FF_Overseas_Studen_app
flutter pub get
```

---

## 3. Run on Windows Desktop

```powershell
# List available devices (look for "windows (desktop)")
flutter devices

# Run in debug mode with hot reload
flutter run -d windows
```

### Build a Release Executable (Windows)

```powershell
flutter build windows --release
```

The standalone release bundle will be generated at:

```text
build\windows\x64\runner\Release\
```

> Distribute the entire `Release\` folder (including `ff_overseas_student.exe`, `flutter_windows.dll`, plugin DLLs, and `data\`).

---

## 4. Run on Android Emulator / Device (Optional on Windows)

1. Install **Android Studio** and the **Android SDK** (ensure **JDK 17** is configured, as `android/app/build.gradle.kts` targets `JavaVersion.VERSION_17`).
2. Accept Android licenses:
   ```powershell
   flutter doctor --android-licenses
   ```
3. Launch an Android Virtual Device (AVD) from Android Studio or connect a physical Android device with USB Debugging enabled, then run:
   ```powershell
   flutter run -d android
   ```
4. Build a release APK:
   ```powershell
   flutter build apk --release
   ```

---

## 5. Run on Web (Chrome / Edge on Windows)

```powershell
flutter run -d chrome
# or
flutter run -d edge
```

---

## 6. Windows-Specific Notes & Troubleshooting

- **Symlink errors during `flutter pub get` or `flutter build windows`**:
  Confirm **Developer Mode** is enabled in Windows Settings, or run your terminal as Administrator once.
- **`file_picker` / `url_launcher` / `flutter_secure_storage` on Windows**:
  `flutter_secure_storage_windows` uses the Windows Credential Manager / DPAPI; no extra runtime DLL installation is required beyond the Visual Studio C++ Redistributable bundled/installed on Windows 10/11.
- **Line endings (`CRLF` vs `LF`)**:
  If Git warns about line endings on Windows, run:
  ```powershell
  git config --global core.autocrlf input
  ```
- **Stale CMake cache after pulling updates**:
  ```powershell
  flutter clean
  flutter pub get
  flutter run -d windows
  ```
