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
The app currently uses `http://localhost:8000` in `mobile/lib/core/providers.dart`.
On a real phone, `localhost` points to the phone itself, not your computer.

Change `apiBaseUrlProvider` to your computer LAN IP:

```dart
final apiBaseUrlProvider = Provider<String>((ref) => 'http://192.168.0.10:8000');
```

Then:
- Run backend on host with LAN binding:
```bash
cd backend
export JWT_SECRET_KEY=test-secret-key
PYTHONPATH=.. uvicorn app.main:app --host 0.0.0.0 --port 8000
```
- Allow inbound firewall access on port `8000`.

## 5. Run Directly on Phone (Debug)
```bash
cd mobile
flutter pub get
flutter run
```

Or target explicit device:
```bash
flutter run -d <device-id>
```

## 6. Build Installable APK (Debug/QA)
```bash
cd mobile
flutter build apk --debug
```

Output:
- `mobile/build/app/outputs/flutter-apk/app-debug.apk`

Install:
```bash
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

## 7. Build Release APK
```bash
cd mobile
flutter build apk --release
```

Output:
- `mobile/build/app/outputs/flutter-apk/app-release.apk`

Install:
```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## 8. Build Play Store Bundle (AAB)
```bash
cd mobile
flutter build appbundle --release
```

Output:
- `mobile/build/app/outputs/bundle/release/app-release.aab`

Upload this `.aab` to Google Play Console.

## 9. Release Signing (Required for production)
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

## 10. Common Troubleshooting
- Device not detected:
  - Reconnect USB, re-accept RSA prompt, run `adb kill-server && adb start-server`.
- App cannot hit backend:
  - Check backend host/IP, firewall, same Wi-Fi network, and bound host `0.0.0.0`.
- Install blocked:
  - Allow install from USB/unknown sources on device.
- Build fails:
  - Run `flutter doctor` and fix reported issues.

## 11. Quick Command Set
```bash
# terminal 1 (backend)
cd backend
export JWT_SECRET_KEY=test-secret-key
PYTHONPATH=.. uvicorn app.main:app --host 0.0.0.0 --port 8000

# terminal 2 (mobile)
cd mobile
flutter pub get
flutter run -d <device-id>
```

