# FF Overseas Student Portal (`ff_overseas_student`)

**Fly & Flourish Overseas Educational Consultancy — Student Portal Application**

A cross-platform Flutter application built with Feature-First Clean Architecture, Riverpod state management, GoRouter declarative navigation, and the **Stitch Phygital Trust UI** (Material 3) design system. Includes a built-in offline-first `MockDataStore` persisted via `SharedPreferences`, allowing the full student portal to run standalone out of the box.

---

## Environment Setup Guides

Choose your development / target environment for full step-by-step instructions:

- **Windows**: [docs/README_WINDOWS.md](docs/README_WINDOWS.md) — Windows 10/11 Desktop, Visual Studio C++ toolchain, Developer Mode, and Android Emulator setup.
- **Linux**: [docs/README_LINUX.md](docs/README_LINUX.md) — Linux Desktop (GTK+ 3.0, Clang, CMake, Ninja, `libsecret-1-dev`) and Android setup.
- **macOS**: [docs/README_MACOS.md](docs/README_MACOS.md) — macOS Desktop (macOS 12.0+), iOS Simulator / Device (iOS 15.0+), Xcode, and CocoaPods setup.

---

## Prerequisites (All Environments)

- **Flutter SDK**: `>= 3.24.0` (channel `stable`)
- **Dart SDK**: `^3.5.0` (bundled with Flutter)
- **Git**: For cloning and version control

Verify your local toolchain at any time with:

```bash
flutter doctor -v
```

---

## Quick Start

```bash
# 1. Clone the repository
git clone https://github.com/Richardfeynman-21/FF_Overseas_Studen_app.git
cd FF_Overseas_Studen_app

# 2. Install Flutter & Dart dependencies
flutter pub get

# 3. Verify available devices (desktop, emulator, simulator, or browser)
flutter devices

# 4. Run on your target platform
flutter run -d linux     # Linux desktop
flutter run -d windows   # Windows desktop
flutter run -d macos     # macOS desktop
flutter run -d chrome    # Web (Chrome)
flutter run              # Connected Android / iOS device or emulator
```

> **Offline-First Mock Engine:** By default, the app initializes `MockDataStore` with seeded data (17 universities, 7 application stages, 7 mandatory vault documents, 5 consulate slot cities, AI assistant, and counselor messaging) persisted locally via `SharedPreferences`. No external backend server is required to explore or test the UI.
>
> Backend service base URLs (for optional integration with the Rust/Axum core API on port `8080` and Python/FastAPI catalog service on port `8000`) are configured in `lib/core/constants/api_constants.dart`.

---

## Platform Support Matrix

| Target Platform | Minimum / Configured Toolchain | Run Command | Release Build Command |
|---|---|---|---|
| **Windows** (x64) | Windows 10/11, Visual Studio 2022 (C++ Desktop), CMake >= 3.14, C++17 | `flutter run -d windows` | `flutter build windows --release` |
| **Linux** (x64) | GTK+ 3.0, Clang, CMake >= 3.13, Ninja, `pkg-config`, `libsecret-1-dev` | `flutter run -d linux` | `flutter build linux --release` |
| **macOS** | macOS `12.0+`, Xcode, CocoaPods | `flutter run -d macos` | `flutter build macos --release` |
| **Android** | Android SDK, JDK 17, Gradle `9.3.1` (AGP `9.1.1`) | `flutter run -d android` | `flutter build apk --release` |
| **iOS** | Xcode, CocoaPods, iOS `15.0+` | `flutter run -d ios` | `flutter build ios --release` |
| **Web** | Chrome / Edge | `flutter run -d chrome` | `flutter build web --release` |

---

## Core Features

1. **Dashboard**: Hero banner, application metric cards, dynamic priority actions, 7-stage timeline stepper, and assigned counselor card.
2. **Universities Catalog**: Searchable catalog of 17 global universities, multi-parameter filters (country, degree, intake, tuition), side-by-side comparison matrix (up to 3), shortlisting, and direct "Apply Now".
3. **Applications Pipeline**: 7-stage lifecycle tracking (*Assessment -> Shortlisting -> Submission -> Offer -> Visa -> Pre-Departure -> Departed*), interactive task checklists, and multi-application switcher.
4. **Document Vault**: 7 mandatory document checklists, simulated 4-stage upload progress, verification badges, and security preview modal.
5. **Visa Processing Center & Consultations**: 6-stage visa tracker, 5-city consulate slot tracker, mock interview prep hub, and 7-day rolling consultation booking calendar.
6. **Referral Hub**: Referral code copy/share and rewards tracking ledger.
7. **Dual Chat System**: Seamless switching between the **Fly & Flourish AI Assistant** (NLP-powered quick responses) and **Assigned Human Counselor** messaging with embedded interactive cards.
8. **Student Profile**: Personal details, academic history, English/standardized test scores, and visa history with local persistence.

---

## Project Structure

```text
.
├── lib/
│   ├── main.dart                 # Entry point & SharedPreferences pre-warm
│   ├── app.dart                  # Root MaterialApp.router & theme wiring
│   ├── core/                     # Theme tokens, router, Dio/WS clients, MockDataStore
│   ├── features/                 # Feature-first modules (auth, dashboard, universities,
│   │                             # applications, vault, visa, consultation, referrals, chat, profile)
│   └── shared/widgets/           # Reusable Stitch & glassmorphism UI components
├── test/                         # Unit tests, widget tests, E2E tiers, and standalone runner
├── android/                      # Android native runner (app ID: in.ffoverseas.ff_overseas_student)
├── ios/                          # iOS native runner (iOS 15.0+)
├── macos/                        # macOS native runner (macOS 12.0+)
├── linux/                        # Linux GTK+ 3.0 runner
├── windows/                      # Windows CMake/MSVC runner
├── web/                          # Web entry point & PWA manifest
├── assets/                       # Logos, avatars, and university crests
├── docs/                         # Platform-specific run & setup READMEs
├── DESIGN.md                     # Stitch Phygital Trust UI design tokens
├── PROJECT.md                    # Architecture, feature inventory & milestone specs
└── TEST_INFRA.md                 # 5-tier testing architecture documentation
```

---

## Running Tests & Static Analysis

```bash
# Static analysis (flutter_lints)
flutter analyze

# Run full Flutter test suite
flutter test

# Run Tier 1 feature tests
flutter test test/e2e/tier1_features/

# Run unit tests
flutter test test/unit/
```

---

## Optional: Code Generation & Launcher Icons

If you modify `@riverpod` annotations or `flutter_launcher_icons` config in `pubspec.yaml`:

```bash
dart run build_runner build --delete-conflicting-outputs
dart run flutter_launcher_icons
```

---

## Troubleshooting

- **Android `local.properties` missing on a fresh clone**: Running `flutter pub get` or `flutter run` automatically regenerates `android/local.properties` with your local Android SDK and Flutter SDK paths.
- **Desktop plugin build errors after switching OS/branches**: Run `flutter clean && flutter pub get` before rebuilding.
- **Linux/Windows/macOS secure storage**: Ensure OS keyring/secret libraries are installed (`libsecret-1-dev` on Linux; see the platform READMEs in `docs/`).
