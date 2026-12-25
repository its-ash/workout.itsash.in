# Workout

Evidence-based 4-week progressive gym planner with animated demos, set rest countdowns, and auto cardio finishers. Works offline.

**[Website](https://workout.itsash.in)** · **[Download APK](https://github.com/its-ash/workout.itsash.in/releases/latest/download/workout.apk)** · Get it in **[Ash Store](https://store.itsash.in)**

The Android version of the Workout web app. The original Nuxt PWA is kept on the [`master` branch](https://github.com/its-ash/workout.itsash.in/tree/master).

## Features

- **Google Health**. In Workout Settings, select **Connect and auto-sync** and grant exercise write access. In Google Health, open **Connections → Partner apps** and allow exercise imports from Health Connect. Workout queues new completed sessions and standalone cardio when the timer finishes. Set counts appear in session notes. Disconnect stops future writes. Manage existing records in Health Connect.

- **4-Week Progressive Rotation + Week 5 Deload** (4-Day Upper/Lower default): Controlled Full-ROM Foundation (Week 1), Heavy Mechanical Tension (Week 2), Antagonist Supersets (Week 3), Peak Intensification with final-set finishers (Week 4), and Recovery Deload (Week 5).
- **4 Evidence-Based Splits**: Switch anytime between 4-Day Upper/Lower, 3-Day Full-Body, 5-Day Hybrid ULPPL, and 6-Day Push/Pull/Legs.
- **Auto Cardio Finisher**: Every workout session appends a matched conditioning protocol (12-3-30 Incline Walk, Zone 2 Walk, Low-Impact HIIT, or Interval Walking) with full-screen audio-cued timers.
- **99 Bundled Exercise & Stretch Demos**: Animated offline GIF demos with target muscles, equipment, coaching cues, and step-by-step instructions in English and Hindi.
- **Interactive Set Logging & Auto Rest Timer**: Tap sets during an active session to auto-start the prescribed rest countdown (`-15s` / `+15s`, audio beep).
- **Blueprint & Guardrails**: 7-day master schedule, weekly cycle map, execution rules, and body recomposition guardrails (caloric deficit, protein, steps, sleep).
- **Calendar & Share Export**: Stop & export saves a 1080 px Obsidian + Electric Volt summary PNG to `Pictures/Workout`, opens Calendar insert, and shares anywhere.
- **Privacy-First**: No account, no ads, no tracking. Internet is used only to check for app updates.

## Install

- **Ash Store**: install [Ash Store](https://store.itsash.in) once, then install and update Workout from it.
- **APK**: download the [latest APK](https://github.com/its-ash/workout.itsash.in/releases/latest/download/workout.apk) on your phone and open it. Allow your browser to install unknown apps if Android asks.

Requires Android 8.0 or newer.

## Develop

Needs Flutter ≥ 3.44 and the shared theme package at `../theme`.

```bash
make run      # run on a connected device
make test     # analyze + tests
make build    # release APK
make import   # re-pick demos from origin/master (or WEB=/path/to/checkout)
make deploy   # bump version, build, tag, push, GitHub release (see store.mk)
```

## Release

`make deploy` follows the Ash Store kit (`store.mk`, `store.json`): it bumps the version in `pubspec.yaml`, builds, commits, tags `vX.Y.Z`, pushes, and publishes a GitHub release with `workout.apk`. Ash Store and the landing page pick up the new version automatically.

## Project layout

```
lib/
  core/        sessions (4 splits + 5-week cycle), blueprint, plan, intervals, stretches, matcher
  data/        demos.dart: bundled demo library
  theme/       bento_palette.dart: Obsidian Dark + Electric Volt palette
  state/       WorkoutStore, RestTimer, IntervalTimer, LiveStatus
  platform/    channel to MainActivity.kt: beep, keep screen on, calendar, save/share
  screens/     home, exercise sheet, stretching sheet, interval timer, session complete, settings
  widgets/     ActiveWorkoutView, CardioTab, BlueprintTab, DemoGif, SessionSummaryCard
assets/
  data/demos.json   focus|exercise -> demo metadata & EN/HI instructions (generated)
  gifs/             99 bundled demo & stretch GIFs (generated)
  icon/             launcher icon sources
tool/import_web.dart
android/app/src/main/kotlin/com/itsash/workout/MainActivity.kt
```

## License

No license file is included yet. Exercise demos © Gym visual (https://gymvisual.com/).

Built by [itsash.in](https://itsash.in).
