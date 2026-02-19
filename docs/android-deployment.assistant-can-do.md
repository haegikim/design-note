# What Derpy (the assistant) can do

## Documentation & planning
- Rewrite/clarify `android-deployment.md` (step order, copy/paste-safe commands, links to official docs).
- Add missing cases:
  - Android emulator networking (`10.0.2.2` instead of `localhost`).
  - iOS notes (if you want parity in docs).
  - WSL2 vs native Linux/macOS differences (adb/USB passthrough, firewall).

## Code changes to make deployment easier (optional improvements)
- Refactor the hard-coded backend URL (`mobile/lib/core/providers.dart`) to be configurable via:
  - `--dart-define=API_BASE_URL=http://<ip>:8000`
  - build flavors (dev/qa/prod)
  - `.env` style config (if you prefer)
- Add a safe default + clear error message when the backend is unreachable.
- Add a small “environment switcher” UI/debug screen if you want to toggle backend URL without rebuilding.

## Automation helpers
- Create scripts/Makefile targets to run common flows, e.g.:
  - `make backend:lan` → run uvicorn on `0.0.0.0:8000`
  - `make android:run` → `flutter run -d <device>`
  - `make android:apk-debug` / `make android:apk-release`
- Add a script that prints your current LAN IP (and warns if you’re on the wrong network interface).

## Build/signing guidance
- Add/verify Gradle signing config snippets for `mobile/android/app/build.gradle`.
- Add a `.gitignore` entry for `mobile/android/key.properties` (and any keystore paths).
- Provide a checklist for Play Console upload/release.

## Troubleshooting support
- Help diagnose:
  - `adb devices` / RSA prompt issues
  - Flutter/Gradle build failures (`flutter doctor`, `gradlew` output)
  - Phone can’t reach backend (IP, firewall, Wi‑Fi isolation, binding to `0.0.0.0`)
- If you paste logs, I can interpret them and propose the next fixes.

## What I *cannot* do
- Physically interact with your Android device (enable USB debugging, tap RSA prompt, plug/unplug cable).
- Access your phone’s UI unless you provide a screen recording/screenshot or remote-control setup.
- Securely store your production keystore for you—**you** must retain it and back it up safely.
