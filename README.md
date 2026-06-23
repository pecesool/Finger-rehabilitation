# Finger Rehabilitation (Finger-rehabilitation)

Mobile app + Arduino hardware for hand motor rehabilitation (Flutter)

Maintainer: Zhassulan Baimyshev — https://www.linkedin.com/in/zhassulan-baimyshev/

Summary

A Flutter mobile application that connects to an Arduino with pressure sensors (FSRs) over Bluetooth to provide rehabilitation exercises, session tracking, and charts.

Highlights

- Hardware: Arduino Nano + HC-05 Bluetooth + 5x FSR sensors
- App: Flutter (Android-first, BLE/classic BT limitations for iOS)
- Data: SQLite for session history

How to run

1. Install Flutter.
2. From project root:

```bash
flutter pub get
dart run build_runner build
flutter run
```

Notes

- iOS does not support classic Bluetooth modules like HC-05 — use BLE (ESP32) for iOS compatibility.
- See `README.md` in repo for detailed walkthrough and hardware notes.
