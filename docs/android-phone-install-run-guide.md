# Android Phone Install/Run Guide

This guide explains how to install and run the **Design Note** Flutter mobile app on an Android phone.

It assumes:
- the backend is running on this machine
- the phone connects to the same Tailscale tailnet
- you want to install the app from your development machine with Flutter

---

## 1. Prerequisites

### On your computer
You need:
- Flutter installed
- Android SDK / platform tools installed
- `adb` available in your shell

### On your phone
You need:
- Developer options enabled
- USB debugging enabled
- Tailscale installed and connected to the same tailnet

---

## 2. Confirm the backend is reachable

The app is configured to call this backend over Tailscale:

```text
http://sungsim-haegikim.tail0d1c7e.ts.net:8080
```

Before launching the app, confirm the backend responds from your computer:

```bash
curl http://sungsim-haegikim.tail0d1c7e.ts.net:8080/health
```

Expected response:

```json
{"status":"healthy"}
```

If this fails, fix backend/Tailscale access first.

---

## 3. Connect the Android phone by USB

Plug the phone into your computer.

Then run:

```bash
adb devices
```

### If the device shows as unauthorized
- unlock the phone
- accept the USB debugging / RSA prompt
- run `adb devices` again

You want to see the device listed as:

```text
device
```

### If adb is flaky
Run:

```bash
adb kill-server
adb start-server
adb devices
```

---

## 4. Open the Flutter app directory

```bash
cd ~/kode/design-note/mobile
```

---

## 5. Install Flutter dependencies

```bash
flutter pub get
```

---

## 6. Confirm Flutter sees the phone

```bash
flutter devices
```

Your Android phone should appear in the device list.

If multiple devices are connected, note the Android device id.

---

## 7. Run the app on the phone

### Standard path

```bash
flutter run
```

### If multiple devices are connected

```bash
flutter run -d <device-id>
```

You can get `<device-id>` from `flutter devices`.

This command will:
- build the Android app
- install it on the phone
- launch it automatically

---

## 8. Expected runtime behavior

Once launched, the app should send requests to:

```text
http://sungsim-haegikim.tail0d1c7e.ts.net:8080
```

That hostname is the Tailscale MagicDNS name for this machine.

The mobile app was updated to:
- use this MagicDNS hostname instead of a raw `100.x` IP
- allow cleartext HTTP on Android

That makes Tailscale phone access more stable than a hardcoded tailnet IP.

---

## 9. Browser check on the phone

If you want to verify raw connectivity on the phone before launching the app, open this URL in the phone browser:

```text
http://sungsim-haegikim.tail0d1c7e.ts.net:8080/health
```

Expected response:

```json
{"status":"healthy"}
```

Important:
- the root URL may return `404 Not Found`
- that does **not** necessarily mean the backend is broken
- nginx is currently routing API-related paths, not serving a homepage

---

## 10. Troubleshooting

### Problem: `adb devices` does not show the phone
Check:
- phone is unlocked
- USB debugging is enabled
- USB cable supports data
- RSA prompt was accepted

Then try:

```bash
adb kill-server
adb start-server
adb devices
```

---

### Problem: `flutter devices` does not show the phone
Check:
- `adb devices` shows the phone as `device`
- Android SDK is installed correctly
- Flutter is installed correctly

Then run:

```bash
flutter doctor
```

---

### Problem: the app installs but cannot talk to the backend
Check these in order:

1. Tailscale is connected on the phone
2. the backend stack is running on this machine
3. this URL works from the phone browser:

```text
http://sungsim-haegikim.tail0d1c7e.ts.net:8080/health
```

If that URL fails on the phone, the app will fail too.

---

### Problem: browser root returns 404
That is expected with the current nginx config.
Use:

```text
http://sungsim-haegikim.tail0d1c7e.ts.net:8080/health
```

for connectivity verification instead.

---

## 11. Optional: build APK manually

If you want an APK instead of `flutter run`:

```bash
cd ~/kode/design-note/mobile
flutter build apk
```

Then install it with:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

For first-time testing, `flutter run` is still the easier path.

---

## 12. Recommended exact command sequence

Run these on your computer:

```bash
adb devices
curl http://sungsim-haegikim.tail0d1c7e.ts.net:8080/health
cd ~/kode/design-note/mobile
flutter pub get
flutter devices
flutter run
```

---

## 13. Key reminder

This repo is a **Flutter mobile app + backend API**, not a web app.

So the normal phone workflow is:
- backend runs on this machine
- phone connects over Tailscale
- app is installed with Flutter / adb
- app talks to the backend API in the background
