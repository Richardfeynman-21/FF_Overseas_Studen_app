# Running on Linux (`ff_overseas_student`)

This guide covers building and running the **FF Overseas Student Portal** natively on **Linux Desktop** (Ubuntu/Debian, Fedora, Arch) as well as on **Android** from a Linux host.

---

## 1. Prerequisites

1. **Flutter SDK (`>= 3.24.0`, Dart `^3.5.0`)**:
   - Install via [https://docs.flutter.dev/get-started/install/linux](https://docs.flutter.dev/get-started/install/linux) and add `flutter/bin` to your `PATH` (e.g. in `~/.bashrc` or `~/.zshrc`).
2. **Linux Desktop Build Dependencies** (required by `linux/CMakeLists.txt` and `pubspec.yaml` plugins such as `flutter_secure_storage_linux`, `url_launcher_linux`, `file_selector_linux`):
   - CMake (`>= 3.13`), Clang, Ninja, `pkg-config`, GTK+ 3.0 development headers, and `libsecret-1-dev` (for `flutter_secure_storage_linux`).

### Install System Packages

**Ubuntu / Debian:**

```bash
sudo apt-get update
sudo apt-get install -y \
  clang cmake ninja-build pkg-config \
  libgtk-3-dev liblzma-dev libstdc++-12-dev \
  libsecret-1-dev libjsoncpp-dev
```

**Fedora:**

```bash
sudo dnf install -y \
  clang cmake ninja-build pkgconf-pkg-config \
  gtk3-devel xz-devel libstdc++-devel \
  libsecret-devel jsoncpp-devel
```

**Arch Linux:**

```bash
sudo pacman -S --needed \
  clang cmake ninja pkgconf \
  gtk3 xz libsecret jsoncpp
```

Verify your toolchain:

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

## 3. Run on Linux Desktop

```bash
# Confirm "linux (desktop)" is available
flutter devices

# Run in debug mode with hot reload
flutter run -d linux
```

### Build a Release Bundle (Linux)

```bash
flutter build linux --release
```

The standalone release bundle will be generated at:

```text
build/linux/x64/release/bundle/
```

Run the compiled binary directly with:

```bash
./build/linux/x64/release/bundle/ff_overseas_student
```

---

## 4. Run on Android Device / Emulator (Linux Host)

The Android project (`android/app/build.gradle.kts`, `android/settings.gradle.kts`) uses **Gradle 9.3.1**, **AGP 9.1.1**, and **Java 17**.

1. Install **Android Studio** or the Android command-line tools and **JDK 17**:
   ```bash
   sudo apt-get install -y openjdk-17-jdk
   ```
2. Configure Android SDK & accept licenses:
   ```bash
   flutter doctor --android-licenses
   ```
3. Run on a connected Android device or emulator:
   ```bash
   flutter run -d android
   ```
4. Build a release APK:
   ```bash
   flutter build apk --release
   ```
   Output APK: `build/app/outputs/flutter-apk/app-release.apk`.

---

## 5. Run on Web (Chrome on Linux)

```bash
flutter run -d chrome
```

---

## 6. Linux-Specific Notes & Troubleshooting

- **`flutter_secure_storage` / `libsecret` errors in headless or minimal window managers**:
  `flutter_secure_storage_linux` requires a running Secret Service daemon (`gnome-keyring-daemon` or `kwallet`). If you are running under a minimal WM (e.g., i3/Sway), ensure `gnome-keyring-daemon` and a D-Bus session are active.
- **`pkg-config` cannot find `gtk+-3.0`**:
  Make sure `libgtk-3-dev` (Debian/Ubuntu) or `gtk3-devel` (Fedora) is installed, then run `flutter clean && flutter pub get`.
- **`local.properties` / Gradle cache issues**:
  `flutter pub get` regenerates `android/local.properties` automatically. If Gradle fails with a corrupted cache, clean `android/.gradle/` and run `flutter clean`.
- **Running Tests on Linux**:
  ```bash
  flutter analyze
  flutter test
  ```
