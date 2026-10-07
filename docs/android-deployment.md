# Android Deployment Guide

## Goal
Install and run the Design Note mobile app on a real Android phone.

## 1. Prerequisites
- Android phone + USB cable
- Developer Options enabled on phone
- USB debugging enabled on phone
- Flutter SDK installed
- Android SDK + platform tools installed (`adb`)

## 2. Phone Setup
1. On Android device:
   - Settings -> About phone -> tap **Build number** 7 times.
   - Settings -> Developer options -> enable **USB debugging**.
2. Connect phone to your computer with USB.
3. Accept RSA debugging prompt on device.

## 3. Verify Device Connection
```bash
flutter devices
adb devices
```

You should see your phone listed (for example: `R3CN... device`).

## 4. Configure Backend URL for Phone

The mobile app supports two backend connectivity modes:

### Option A: Cloud Production (Fly.io + Supabase) [Recommended]
No local IP configuration needed! Pass the production Fly.io backend URL during run/build:
```bash
flutter run --dart-define=API_BASE_URL=https://<YOUR-FLY-APP-NAME>.fly.dev
```
*(See [Cloud Deployment Guide](file:///home/hgkim/kode/design-note/docs/deploy_fly_supabase.md) for deploying to Fly.io & Supabase).*

### Option B: Local LAN / Tailscale Development
If testing locally on the same Wi-Fi or via Tailscale MagicDNS:
- **Tailscale MagicDNS (Default fallback):** `http://sungsim-haegikim.tail0d1c7e.ts.net:8080`
- **Or pass your local Wi-Fi LAN IP:**
  ```bash
  flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8000
  ```

Start local backend with host binding:
```bash
cd backend
export JWT_SECRET_KEY=test-secret-key
PYTHONPATH=.. uvicorn app.main:app --host 0.0.0.0 --port 8000
```

---

## 5. Run Directly on Phone (Debug)
```bash
cd mobile
flutter pub get
flutter run -d <device-id> --dart-define=API_BASE_URL=https://<YOUR-FLY-APP-NAME>.fly.dev
```

---

## 6. Build Installable APK (Debug / QA Testers)
```bash
cd mobile
flutter build apk --debug --dart-define=API_BASE_URL=https://<YOUR-FLY-APP-NAME>.fly.dev
```

Output:
* `mobile/build/app/outputs/flutter-apk/app-debug.apk`

Install on connected phone:
```bash
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

---

## 7. Build Standalone Release APK
```bash
cd mobile
flutter build apk --release --dart-define=API_BASE_URL=https://<YOUR-FLY-APP-NAME>.fly.dev
```

Output:
* `mobile/build/app/outputs/flutter-apk/app-release.apk`

Install on connected phone:
```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

---

## 8. Build Play Store Bundle (AAB)
```bash
cd mobile
flutter build appbundle --release --dart-define=API_BASE_URL=https://<YOUR-FLY-APP-NAME>.fly.dev
```

Output:
* `mobile/build/app/outputs/bundle/release/app-release.aab`

Upload this `.aab` to Google Play Console.

---

## 9. Release Signing (Required for Production)
Create keystore:
```bash
keytool -genkey -v -keystore ~/design-note-upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias design-note
```

Create `mobile/android/key.properties`:
```properties
storePassword=<store-password>
keyPassword=<key-password>
keyAlias=design-note
storeFile=/home/<user>/design-note-upload-keystore.jks
```

Then ensure `mobile/android/app/build.gradle` reads `key.properties` and uses `signingConfigs.release`.

---

## 10. Common Troubleshooting
- **Device not detected:**
  - Reconnect USB, re-accept RSA prompt, run `adb kill-server && adb start-server`.
- **App cannot hit backend:**
  - If using Fly.io, check `https://<YOUR-FLY-APP-NAME>.fly.dev/health`.
  - If using local LAN, check firewall, ensure device is on the same Wi-Fi, and backend is bound to `0.0.0.0`.
- **Install blocked:**
  - Allow install from USB / unknown sources on Android device.
- **Build fails:**
  - Run `flutter doctor` and verify Android toolchain and licenses.

---

## 11. Quick Command Summary
```bash
# Debug run pointing to Cloud Fly.io backend
cd mobile
flutter run -d <device-id> --dart-define=API_BASE_URL=https://<YOUR-FLY-APP-NAME>.fly.dev

# Build standalone release APK
flutter build apk --release --dart-define=API_BASE_URL=https://<YOUR-FLY-APP-NAME>.fly.dev
```


