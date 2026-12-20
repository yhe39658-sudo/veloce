<div align="center">

<img src="assets/icon.png" width="128" alt="Veloce logo" />

# Veloce

**Train with rhythm. Run with records.**

Free · Open source · No ads · No subscription · All data stays on your phone

[![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.10+-0175C2?logo=dart)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Android-7.0%2B-3DDC84?logo=android)](https://www.android.com)

[简体中文](README.md) | English

</div>

---

## What is Veloce

**Veloce** is a free, open-source Android fitness app: **strength training + cardio/running + diet tracking**, all in one.

- Write a plan, see today's workout immediately
- After each set, the rest timer starts automatically — no separate stopwatch
- Track GPS route, distance and pace on your run
- All data lives in a local SQLite database: no account, no network, no tracking

> Veloce is built on [Kaiji-Z/workout-timer](https://github.com/Kaiji-Z/workout-timer) (MIT License).

## Features

### 🏋️ Training
- **Workout timer**: tap Start to count up → tap Finish to start the rest countdown automatically
- **Per-exercise rest time** override (falls back to the plan default)
- **Reps per set are written into the plan** — the workout walks you through set by set
- **Weekly recurring plans**: enter once, repeat every week; today's workout shows right away
- **Daily check-in**: tap manually, or it counts automatically when you start a workout
- **History & stats**: weight × reps per set, volume, estimated 1RM, muscle distribution, recovery, habit heatmap

### 📚 Exercise library (100 curated exercises · 8 categories)
Chest · Back · Shoulders · Arms · Legs & Glutes · Core · Cardio · Other

- Filter by difficulty (beginner / intermediate / advanced), equipment (bodyweight / dumbbell / barbell / machine / cable) and movement pattern (push / pull / squat / hinge / core)
- Beginner-first ordering and a "beginner picks" section in each category
- Chinese and English names and instructions

### 🏃 Cardio & running
- **Running mode**: GPS route, distance, pace and map (OpenStreetMap, free & open)
- **Cardio mode follows the exercise**: running → running mode, brisk walking → walking mode, swimming → swimming mode (distance entered manually)
- **When today's plan is cardio, tapping "Start workout" jumps straight into the matching mode**
- Optional target duration / distance

### 🍽 Diet plan
- Manual entry (meals / calories / protein …)
- Text AI import: paste free-form text, it gets parsed into structured entries

### ⏰ Reminders
- Local workout reminders (daily / specific dates)

## Download

Grab the latest APK from **[Releases](../../releases)** (Android 7.0+).

- The current trial build is signed with a **debug key**; a proper release signing will come later.

## Build from source

Requires Flutter 3.47.1 (Dart 3.13.1), Android SDK 36 and JDK 21.

```bash
flutter pub get
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Tech stack

Flutter / Dart, sqflite (local SQLite, no backend), geolocator (GPS), flutter_local_notifications, flutter_map (OpenStreetMap), provider.

## License & credits

Veloce is released under the [MIT License](LICENSE).

- Original project: [Kaiji-Z/workout-timer](https://github.com/Kaiji-Z/workout-timer) — Copyright (c) 2026 Kai Zhang, MIT License
- Exercise data: [yuhonas/free-exercise-db](https://github.com/yuhonas/free-exercise-db) (Public Domain)
- Font: Rajdhani (SIL Open Font License)
- Map: © OpenStreetMap contributors

## Disclaimer

Veloce is a personal workout tracker, not medical advice. Please assess your own health before exercising.
