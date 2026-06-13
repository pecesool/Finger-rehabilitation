# 💪 Finger Rehab

**Because hand therapists are expensive, but Arduino is not.**

## What the hell is this

Mobile app for hand motor rehabilitation after stroke/injury/just because your fingers don't listen. Connect 5 pressure sensors to Arduino, squeeze them like a gym — the app counts, builds charts, and gives recommendations.

## Why this is better than buying ready-made

| Ready-made solution | This |
|---------------------|------|
| $5000 | $15 on AliExpress |
| Proprietary software | Open source, do what you want |
| Tied to a hospital | Works anywhere there's Bluetooth |
| Boring 90s interface | Flutter + Material You, looks like 2026 |

## Hardware

- **Arduino Nano** — the brain that reads sensors
- **5x FSR 402** — sensitive skins you crush with fingers
- **HC-05** — Bluetooth module that sends data to phone
- **470Ω resistors** — because 10kΩ is for weaklings, we need real pressure

## Software

- **Flutter 3.41** — because Xamarin is dead and React Native is for frontend devs
- **Dart** — language you'll learn in a weekend if you know C#
- **SQLite** — database that doesn't need a server
- **fl_chart** — charts that look better than your Excel

## How it works

1. Pair HC-05 with your phone (PIN is 1234 btw)
2. Open the app, hit "Connect"
3. Squeeze sensors with fingers — see a colored hand that turns red from effort
4. Finish session — saved to history
5. View growth charts, get recommendations
6. Repeat until fingers are made of steel

## Installation

```bash
# Clone
git clone https://github.com/USERNAME/finger-rehab.git

# Dependencies
flutter pub get

# Run on phone
flutter run
```

## Architecture

```
lib/
├── models/          # Data, Newton calibration
├── services/        # Bluetooth + SQLite
├── screens/         # 4 screens: Connect, Train, History, Report
└── widgets/         # Realistic hand (not circles, actual fingers)
```

## Calibration

Arduino ADC 0-1023 → 0-150 N. Why quadratic? Because FSR is non-linear, and we want light touch to not give 1000 while strong pressure does.

## Bugs & Features

- **Bug**: iOS doesn't support classic Bluetooth. Fix: buy ESP32 with BLE or live with Android.
- **Feature**: Crosstalk between fingers? Add 470Ω resistors and enjoy life.
- **Feature**: Interface doesn't fit? SingleChildScrollView, baby.

## Contributing

PRs accepted. But if you want to add iOS support — buy me an iPhone for testing first.

## License

MIT — do whatever, but if you become a millionaire on this project, buy me a coffee.

---

**Made with ❤️, sweat and blood, because Flutter + Android Gradle Plugin is pain.**
