# PadosiPro Nano — Mobile App

Flutter client (`1.0.0+1`) for PadosiPro Nano, built with `provider`, `http`, and `flutter_secure_storage`.

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK `^3.11.1`)
- Android Studio / Android SDK for emulator or release APK builds
- Running PadosiPro Nano backend (see the [root README](../README.md))

## Configuration

Update `baseUrl` in [`lib/services/api_client.dart`](lib/services/api_client.dart) before running:

- **Android Emulator:** `http://10.0.2.2:8000` (default)
- **Physical Android Device (same Wi-Fi):** your machine's LAN IP (e.g., `http://192.168.1.x:8000`, found on macOS with `ipconfig getifaddr en0`)

## Project Structure

```text
mobile/lib/
├── main.dart
├── theme.dart
├── models/     # Data models (profile, task)
├── services/   # ApiClient and auth, profile, task, session storage services
├── state/      # AppState (ChangeNotifier)
└── screens/    # Auth, onboarding, tab shell, home, task selection, and profile screens
```

## Common Commands

```bash
# Install dependencies
flutter pub get

# Run on a connected device or emulator
flutter run

# Run widget tests
flutter test

# Build release APK -> build/app/outputs/flutter-apk/app-release.apk
flutter build apk --release
```
