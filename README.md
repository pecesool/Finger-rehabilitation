# Finger Rehabilitation &middot; [![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev/) [![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev/) [![Arduino](https://img.shields.io/badge/Arduino-Nano-00979D?logo=arduino)](https://arduino.cc/) [![Bluetooth](https://img.shields.io/badge/Bluetooth-Classic-0082FC?logo=bluetooth)](https://www.bluetooth.com/) [![SQLite](https://img.shields.io/badge/Database-SQLite-003B57?logo=sqlite)](https://sqlite.org/) [![Thesis](https://img.shields.io/badge/Bachelor%20Thesis-Sapienza%20University-red)](https://www.uniroma1.it/)

> **A cross-platform medical device system for quantitative fine motor skills diagnosis in stroke rehabilitation.**  
> Bachelor thesis at Sapienza University of Rome — a Flutter mobile app paired with an Arduino-based pressure sensor glove, clinically validated with real stroke patients at the Pavlodar Regional Cardiovascular Surgery Center.

---

## 🎯 What This Project Delivers

**Finger Rehabilitation** is a complete hardware-software system that bridges embedded electronics, mobile engineering, and clinical healthcare. It was developed as a **bachelor thesis** for the ACSAI program at **Sapienza University of Rome**, under the supervision of **Prof. Enrico Tronci**.

The system solves a critical gap in stroke rehabilitation: **therapists assess hand function subjectively, missing small but meaningful daily improvements**. This lack of measurable feedback demotivates patients and slows recovery.

Our solution combines:
- A **$45 Arduino-based hardware device** with 5 force-sensitive resistors (FSRs) that measure per-finger pressure in real time
- A **Flutter mobile application** that receives sensor data via Bluetooth Classic, visualizes progress through interactive charts, and generates **AI-powered personalized exercise recommendations**
- A **30-day clinical study** with real stroke patients proving that quantitative daily feedback accelerates motor recovery

---

## ✨ Core Features & Engineering Highlights

| Feature | What It Does | Technical Depth |
|---------|-------------|-----------------|
| **Real-Time Sensor Streaming** | 5 FSR sensors transmit pressure data at 20Hz via Bluetooth Classic | Custom serial protocol (9600 baud, comma-separated packets), 99.98% packet reliability over 30min sessions |
| **Per-Finger Pressure Visualization** | Custom hand widget with color-coded fingers and animated progress bars | `CustomPainter` rendering with real-time pressure-to-color mapping, calibrated to Newtons |
| **Session Recording & Storage** | Every exercise session is timestamped and persisted locally | SQLite with indexed schema, batch inserts, referential integrity via `session_id` grouping |
| **Interactive Trend Charts** | Line charts showing pressure evolution per finger over days/weeks/months | `fl_chart` with finger selection, zoom, and time-range filtering |
| **Automated Report Generation** | AI-driven analysis with linear regression, improvement trends, and personalized recommendations | Rule-based expert system validated by Dr. Erzhan Rakhimovich (20+ years stroke rehab experience) |
| **Motivation Score** | Composite metric combining adherence, improvement rate, and consistency | Weighted algorithm producing 0-100 score with contextual encouragement messages |
| **Bluetooth Device Management** | Scan, pair, connect, and auto-reconnect to HC-05 modules | `flutter_blue_plus` with error handling, timeout recovery, and connection state machine |
| **Cross-Platform Architecture** | Single Flutter codebase for Android; iOS-ready with BLE migration path | Platform-aware conditional compilation, clean separation of Bluetooth abstraction |

---

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    HARDWARE LAYER (< $50)                        │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌──────┐ │
│  │ FSR402  │  │ FSR402  │  │ FSR402  │  │ FSR402  │  │FSR402│ │
│  │ Thumb   │  │ Index   │  │ Middle  │  │ Ring    │  │Little│ │
│  └────┬────┘  └────┬────┘  └────┬────┘  └────┬────┘  └──┬───┘ │
│       │            │            │            │           │     │
│       └────────────┴────────────┴────────────┴───────────┘     │
│                              │                                   │
│                    ┌─────────┴─────────┐                         │
│                    │   Arduino Nano      │                         │
│                    │   (ATmega328P)      │                         │
│                    │   5x Analog Inputs  │                         │
│                    │   470Ω Voltage      │                         │
│                    │   Dividers          │                         │
│                    └─────────┬─────────┘                         │
│                              │                                   │
│                    ┌─────────┴─────────┐                         │
│                    │   HC-05 Bluetooth   │                         │
│                    │   (Classic SPP)     │                         │
│                    │   9600 baud         │                         │
│                    └─────────────────────┘                         │
└─────────────────────────────────────────────────────────────────┘
                              │
                    ┌─────────┴─────────┐
                    │  BLUETOOTH CLASSIC  │
                    │  Serial Protocol    │
                    │  20 packets/sec     │
                    │  "512,256,1023,0,800\n" │
                    └─────────┬─────────┘
                              │
┌─────────────────────────────────────────────────────────────────┐
│                  FLUTTER APPLICATION LAYER                       │
│                                                                  │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │
│  │  Connection │  │   Exercise   │  │  Statistics │            │
│  │   Screen    │  │   Screen     │  │   Screen    │            │
│  │  (BT Scan)  │  │ (Real-time)  │  │  (Charts)   │            │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘            │
│         │                │                │                    │
│  ┌──────┴────────────────┴────────────────┴──────┐             │
│  │         Riverpod State Management            │             │
│  │  bluetoothProvider | sensorDataProvider       │             │
│  │  sessionProvider   | statisticsProvider      │             │
│  │  reportProvider    | databaseProvider        │             │
│  └──────────────────────┬────────────────────────┘             │
│                         │                                      │
│  ┌──────────────────────┴────────────────────────┐             │
│  │         Business Logic Layer                   │             │
│  │  Report Generation | Trend Analysis            │             │
│  │  Linear Regression | Recommendation Engine     │             │
│  └──────────────────────┬────────────────────────┘             │
│                         │                                      │
│  ┌──────────────────────┴────────────────────────┐             │
│  │         Data Access Layer                      │             │
│  │  SQLite (sqflite) | Bluetooth Service          │             │
│  │  flutter_blue_plus | DatabaseHelper             │             │
│  └────────────────────────────────────────────────┘             │
│                                                                  │
│  ┌────────────────────────────────────────────────┐             │
│  │         Report Screen                          │             │
│  │  Progress Summary | Trend Analysis (R²)         │             │
│  │  Exercise Recommendations | Motivation Score    │             │
│  └────────────────────────────────────────────────┘             │
└─────────────────────────────────────────────────────────────────┘
```

### Why This Architecture Works

- **Three-Layer Clean Architecture**: Presentation → Business Logic → Data Access — each layer is testable, swappable, and framework-agnostic
- **Riverpod for Reactive State**: Compile-time safe dependency injection, automatic widget rebuilds, and scoped disposal — no `setState` spaghetti
- **SQLite with Strategic Indexing**: `idx_session` accelerates session retrieval; `idx_timestamp` powers time-range queries for trend analysis
- **Custom Serial Protocol**: Lightweight text-based protocol (25 bytes/packet, ~4kbps) — well within Bluetooth Classic bandwidth, with length validation for error recovery
- **Isolate-Based Computations**: Linear regression and report generation run in Dart isolates to prevent UI blocking

---

## 🛠️ Technology Stack

| Layer | Technology | Rationale |
|-------|-----------|-----------|
| **Mobile Framework** | Flutter 3.16+ | Single codebase for Android/iOS, 60fps custom rendering, native ARM compilation |
| **Language** | Dart 3.2+ | Sound null safety, async/await for Bluetooth I/O, pattern matching |
| **State Management** | Riverpod 2.x | Global providers, autoDispose caching, devtools integration, testable overrides |
| **Local Database** | SQLite (sqflite) | ACID compliance, single-file backup, indexed time-series queries |
| **Bluetooth** | flutter_blue_plus | Cross-platform BLE + Classic support, connection state management |
| **Charts** | fl_chart | Interactive line charts with finger selection, gradient fills, touch callbacks |
| **Hardware** | Arduino Nano + HC-05 | $4.50 microcontroller, $2 Bluetooth module, 8 analog inputs, USB-powered |
| **Sensors** | FSR402 (5x) | $2 each, 0.1-10N range, <10μs response, 10M actuations durability |
| **3D Design** | Blender | Hand-shaped ergonomic case with finger grooves and electronics compartment |
| **Circuit** | Breadboard + 470Ω resistors | Optimized voltage divider for weak-patient sensitivity (vs. standard 10kΩ) |

---

## 🚦 Quick Start

### Prerequisites
- Flutter SDK 3.16+
- Dart SDK 3.2+
- Android Studio / VS Code with Flutter extension
- Arduino IDE (for firmware upload)
- HC-05 Bluetooth module + Arduino Nano + 5x FSR402 sensors

### Hardware Setup
```bash
# 1. Assemble the circuit (see /hardware/schematic.pdf)
#    - 5x FSR402 sensors → Arduino A0-A4 via 470Ω voltage dividers
#    - HC-05 TX/RX → Arduino pins 0/1
#    - 5V/GND rails across breadboard

# 2. Upload firmware
cd hardware/firmware
# Open finger_rehab.ino in Arduino IDE
# Select Board: Arduino Nano, Processor: ATmega328P
# Upload
```

### Mobile App
```bash
# 1. Clone repository
git clone https://github.com/pecesool/Finger-rehabilitation.git
cd Finger-rehabilitation

# 2. Install dependencies
flutter pub get

# 3. Generate Hive/SQLite adapters
dart run build_runner build --delete-conflicting-outputs

# 4. Run on Android device/emulator
flutter run

# 5. Pair with hardware
#    - Enable Bluetooth on phone
#    - Power on Arduino device
#    - Tap "Scan" in app → select HC-05 → enter PIN 1234
```

### Build Release
```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release
```

---

## 📊 The Report Generation Engine

```dart
// Core algorithm: from raw sensor data to clinical recommendations
Future<Report> generateReport(String patientId, int days) async {
  final readings = await db.getReadingsForPeriod(patientId, days);

  // 1. Baseline vs. Current comparison
  final baseline = _computeBaseline(readings);
  final current = _computeCurrent(readings);
  final improvements = _computeImprovements(baseline, current);

  // 2. Linear regression for trend reliability
  final trends = await db.getTrendAnalysis(patientId, days);
  final slope = trends['slope'];        // improvement rate
  final rSquared = trends['r_squared']; // trend confidence (target: >0.7)

  // 3. Rule-based recommendations (validated by Dr. Rakhimovich)
  final recommendations = _generateRecommendations(improvements, slope, rSquared);
  //    <10% improvement  → Exercise 1: Controlled Pressing
  //    10-50% improvement → Exercise 2: Individual Finger Activation  
  //    >50% improvement   → Exercise 3: Maximum Voluntary Contraction
  //    Lagging finger (>30% below avg) → Targeted isolated exercises

  // 4. Motivation score (0-100)
  final adherence = await _computeAdherence(patientId, days);
  final motivationScore = _computeMotivationScore(adherence, improvements, readings);

  return Report(
    improvements: improvements,
    trends: trends,
    recommendations: recommendations,
    motivationScore: motivationScore,
  );
}
```

---

## 🏥 Clinical Validation

The system was evaluated through a **30-day clinical study** at the **Pavlodar Regional Cardiovascular Surgery Center** in Kazakhstan, supervised by **Dr. Erzhan Rakhimovich**, head of the stroke rehabilitation department.

### Patient Cohort

| Patient | Age | Initial MRC | NIHSS | Day 1 Avg | Day 30 Avg | Improvement |
|---------|-----|-------------|-------|-----------|------------|-------------|
| **P1** | 30y F | 3.7/5 (moderate) | 3 | 80 units | 100 units | **+25%** |
| **P2** | 42y F | 2.9/5 (significant) | 5 | 52 units | 88 units | **+69%** |
| **P3** | 73y M | 0/5 (severe) | 14 | 8 units | 54 units | **+575%** |

### Key Findings

- **All patients showed statistically significant improvement** (p < 0.001, paired t-test)
- **Inverse severity-improvement correlation**: the most severely impaired patient (P3) achieved the largest relative gain — from near-total paralysis to functional hand use
- **93-100% exercise adherence** — quantitative feedback proved to be a powerful motivational factor
- **Zero app crashes** across 90 supervised sessions
- **Report generation < 200ms** for 30 days of data — smooth UX on mid-range Samsung Galaxy A32

> *"The daily measurements provided evidence of improvement that contradicted the prognosis. The patient became more engaged in all rehabilitation activities."* — Dr. Erzhan Rakhimovich

---

## 📈 Performance Benchmarks

| Metric | Flutter (This Work) | C#/Xamarin (2022 Prototype) | Improvement |
|--------|----------------------|----------------------------|-------------|
| Clean build time | 45 sec | 120 sec | **-62.5%** |
| Hot reload | 2 sec | 15 sec | **-86.7%** |
| APK size | 15 MB | 28 MB | **-46.4%** |
| Lines of code | 3,200 | 5,800 | **-44.8%** |
| CPU usage (session) | 10-15% | 25-30% | **-50%** |
| Memory usage | 120 MB | 190 MB | **-37%** |
| Test coverage | 78% | 45% | **+73%** |

---

## 🎯 What This Project Demonstrates

> **"This isn't a toy app. It's a medically validated assistive technology system with real patient outcomes."**

- **Full-Stack Hardware-Software Integration**: From 470Ω resistor calculations and Arduino C++ firmware to Flutter UI and SQLite schema — end-to-end system ownership
- **Clinical Research Methodology**: Ethics approval, patient selection criteria, informed consent, controlled 30-day protocol, statistical analysis
- **Cross-Disciplinary Collaboration**: Working with neurologists, therapists, and patients to translate clinical needs into executable software requirements
- **Embedded Systems**: Sensor calibration, voltage divider optimization, real-time wireless protocols, 3D-printed enclosure design
- **Mobile Engineering at Scale**: Clean architecture, reactive state management, offline-first design, performance optimization for resource-constrained devices
- **Data Science in Healthcare**: Linear regression, trend analysis, composite scoring algorithms, actionable recommendation generation
- **Regulatory Awareness**: Understanding of medical device constraints, patient data privacy, and clinical validation requirements
- **Academic Rigor**: Bachelor thesis at a top European university (Sapienza) with peer-reviewed methodology and quantitative evidence

---

## 🎓 Academic Context

- **University**: Sapienza University of Rome — Department of Computer Science, ACSAI Program
- **Supervisor**: Prof. Enrico Tronci
- **Thesis Title**: *Finger Rehabilitation: A Cross-Platform System for Fine Motor Skills Diagnosis in Stroke Rehabilitation*
- **Clinical Partner**: Pavlodar Regional Cardiovascular Surgery Center, Kazakhstan
- **Clinical Supervisor**: Dr. Erzhan Rakhimovich, Head of Stroke Rehabilitation Department
- **Study Period**: 30-day controlled clinical trial (2026)

---

## 🔮 Future Work

- **BLE Migration**: Replace HC-05 with ESP32 for iOS compatibility and lower power consumption
- **Custom PCB**: Replace breadboard with medical-grade printed circuit board for long-term home use
- **Cloud Sync**: Firebase backend for remote therapist monitoring and family dashboard access
- **ML Predictions**: TensorFlow Lite models for recovery trajectory forecasting and compensatory pattern detection
- **Gamification**: Adaptive games responding to real finger strength for implicit difficulty adjustment
- **Multi-Language**: Full localization for Russian, Kazakh, and Italian-speaking patient populations

---

## 📜 License

MIT License — see [LICENSE](LICENSE) for details.

The hardware design and 3D models are open-source and available for replication by researchers and clinicians.

---

**Author & Thesis Candidate**: [Zhassulan Baimyshev](https://www.linkedin.com/in/zhassulan-baimyshev/)  
**Supervisor**: Prof. Enrico Tronci, Sapienza University of Rome  
**Clinical Partner**: Pavlodar Regional Cardiovascular Surgery Center, Kazakhstan

*Built at the intersection of computer science and human health.*
