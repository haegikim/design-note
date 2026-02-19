# What you need to do (on your side)

## 1) Set up prerequisites
- Have an Android phone + USB cable.
- Enable on the phone:
  - **Developer options**
  - **USB debugging**
- Install locally:
  - Flutter SDK
  - Android SDK + platform tools (`adb`)
- Sanity check:
  - `flutter doctor` (fix anything it reports)

## 2) Connect the phone
1. Plug the phone into your computer via USB.
2. Accept the RSA debugging prompt on the device.
3. Verify detection:
   - `adb devices`
   - `flutter devices`

You should see the phone listed as `device` (not `unauthorized`).

## 3) Make the backend reachable from the phone
- Important: on a real phone, `localhost` means **the phone itself**.
- Update the app’s base URL (currently in `mobile/lib/core/providers.dart`) from:
  - `http://localhost:8000`
  to:
  - `http://<YOUR_COMPUTER_LAN_IP>:8000`

Example:
```dart
final apiBaseUrlProvider = Provider<String>((ref) => 'http://192.168.0.10:8000');
```

## 4) Run the backend bound to LAN + open firewall
- Start backend so it listens on all interfaces:
```bash
cd backend
export JWT_SECRET_KEY=test-secret-key
PYTHONPATH=.. uvicorn app.main:app --host 0.0.0.0 --port 8000
```
- Ensure port **8000** is allowed inbound by your OS firewall.
- Ensure phone + computer are on the **same Wi‑Fi/LAN** (and no AP/client isolation).

## 5) Run on phone (debug)
```bash
cd mobile
flutter pub get
flutter run
```
Or target a specific device:
```bash
flutter run -d <device-id>
```

## 6) Build/install APKs (QA / manual install)
- Debug APK:
```bash
cd mobile
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```
- Release APK:
```bash
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## 7) Build Play Store bundle (AAB)
```bash
cd mobile
flutter build appbundle --release
```
Upload:
- `mobile/build/app/outputs/bundle/release/app-release.aab` to Google Play Console.

## 8) Release signing (production requirement)
- Create a keystore:
```bash
keytool -genkey -v -keystore ~/design-note-upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias design-note
```
- Create `mobile/android/key.properties` with your passwords/path.
- Ensure Gradle uses `signingConfigs.release`.

**Critical:** keep the keystore + passwords safe and backed up. Losing it means you can’t update the Play Store app.

## 9) If something fails
- Paste the exact command + full error output.
- Common quick checks:
  - `adb kill-server && adb start-server`
  - confirm backend IP/port and that uvicorn is running with `--host 0.0.0.0`
  - confirm firewall rules and same network
