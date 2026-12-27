# Stopwatch App

[![Flutter Quality Checks](https://github.com/Khaled-shahien/Stopwatch_App/actions/workflows/flutter-quality.yml/badge.svg)](https://github.com/Khaled-shahien/Stopwatch_App/actions/workflows/flutter-quality.yml)

A stopwatch with laps, built with Flutter, that can be trusted with a long measurement:
it keeps counting while the phone sleeps, while the app is closed and even over a restart
of the phone. No account, no internet and no permissions.

## Screenshots

Captured from the release build on an Android emulator (1080 × 1920).

| Ready | Running | Laps | Undo a reset | Dark theme |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/01-ready.png" width="180" alt="Stopwatch at zero with the start button"> | <img src="docs/screenshots/02-running.png" width="180" alt="Running stopwatch with the ring at a quarter of a minute"> | <img src="docs/screenshots/03-laps.png" width="180" alt="Laps with the fastest and the slowest marked"> | <img src="docs/screenshots/04-undo-reset.png" width="180" alt="Stopwatch at zero with a button to undo the reset"> | <img src="docs/screenshots/05-dark-theme.png" width="180" alt="Laps in the dark theme"> |

<img src="docs/screenshots/06-landscape.png" width="430" alt="Landscape layout with the dial next to the controls and laps">

## Features

- **It never loses the time.** Start it, lock the phone or close the app, and come back
  hours later: the time and the laps are right.
- **Laps that say something.** Each lap has its own time and the total, the current one
  counts along, and the fastest and the slowest are marked. All of them can be copied as
  text.
- **A reset can be undone,** also while the stopwatch runs. It then goes on as if nothing
  had happened.
- Elapsed time to a hundredth of a second, with hours from one hour on. One turn of the
  ring is one minute.
- Light and dark themes, layouts for landscape and tablets, text up to twice the size,
  screen reader labels, and laps that are read out when they are recorded

## How the time is measured

Dart's own `Stopwatch` stands still while an Android phone sleeps and is gone when the app
is closed. The date and time go on, but can be changed by hand or corrected by the
network. So the app uses both clocks of the phone:

- While it runs, it reads the time since the phone was switched on, from `clock_gettime`
  with `CLOCK_BOOTTIME`. That clock never jumps and counts the time asleep.
- With every tap it saves the measurement together with both clocks and the boot ID of the
  system, which changes at every start. When the app opens again, it goes on with the
  first clock. Only after a restart, when that clock began again, it takes the date and
  time.

Where there is no boot ID, a date that went on by over 30 seconds more than the other clock
counts as a restart. On the web and on Windows the app reads no such clock and always uses
the date and time.

## Tech stack

- Flutter with the `material_ui` package
- `ffi` to read the clock of the phone, `shared_preferences` to keep the measurement
- `flutter_test`, and GitHub Actions for formatting, analysis, tests and an Android build

## Architecture

```text
lib/
├── core/                    theme, constants and the format of the time
├── features/stopwatch/
│   ├── data/                the clocks of the phone, and the saved measurement
│   ├── domain/              Session: elapsed time, laps, fastest and slowest
│   └── presentation/        the screen, the dial, the controls and the laps
└── main.dart
```

`Session` is immutable and gets the current time passed in, so it holds no clock. The
screen owns the current one with `setState`. While the stopwatch runs, a ticker redraws
only the dial and the current lap, and rests when the app is not on screen.

## Getting started

```bash
git clone https://github.com/Khaled-shahien/Stopwatch_App.git
cd Stopwatch_App
flutter pub get
flutter run
```

## Testing

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
```

54 tests cover the controls, the laps, undoing a reset, closing the app, restarting the
phone, saved data that cannot be read, and every page on seven screens from a small phone
with double text and split screen to a tablet, light and dark. They use a clock that only
moves when the test says so. One reads the real clock of the computer, and one more, only
on Linux, compares it with the uptime of the system.

## Project status

Developed and tried on Android. The other platform folders come from the Flutter template
and are not tested. There is no published APK, and no notification while it runs in the
background: that would need a permission.

## License

Released under the [MIT License](LICENSE).

## Maintainer

Built and maintained by [Khaled Shahien](https://github.com/Khaled-shahien).
