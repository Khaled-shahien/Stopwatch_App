# Stopwatch App

Stopwatch App is a focused Flutter exercise in timer state, responsive layout,
and clear interaction feedback. It provides start, pause, resume, lap, and reset
controls in a compact mobile interface.

## Screenshots

Captured from the running app on Android.

| Ready | Running | Laps | Paused |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/01-ready.png" width="200" alt="Stopwatch ready state"> | <img src="docs/screenshots/02-running.png" width="200" alt="Stopwatch running state"> | <img src="docs/screenshots/03-laps.png" width="200" alt="Two recorded laps under the dial"> | <img src="docs/screenshots/04-paused.png" width="200" alt="Paused stopwatch with its laps"> |

<img src="docs/screenshots/05-landscape.png" width="430" alt="Landscape layout with the dial next to the controls and laps">

## Features

- Elapsed time to a hundredth of a second, with hours from one hour on; one turn
  of the ring is one minute
- Start, pause, resume and reset
- Laps with their own time and the total, newest first
- Buttons are enabled only when they do something, with labels for screen readers
  and light haptic feedback
- Dial and controls side by side on a phone in landscape; the dial scales with
  the space that is left
- The screen is redrawn only while the stopwatch runs

## Tech stack

- Flutter 3.50 with the `material_ui` package
- `flutter_test` for unit and widget tests
- GitHub Actions for formatting, analysis, and tests

## Architecture

```text
lib/
├── core/
│   ├── constants.dart
│   └── format_elapsed.dart
├── features/stopwatch/presentation/
│   ├── screens/
│   └── widgets/
└── main.dart
```

`StopwatchScreen` owns a Dart `Stopwatch`, which measures the time, and a timer that
only redraws the screen. A late or skipped frame therefore never changes the
result. The dial, controls and lap list are stateless widgets, and tests pass in
a stopwatch they control.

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

Seven tests cover the controls, laps, time formatting, and small, landscape and
tablet screens with large text. GitHub Actions repeats formatting, analysis, and tests on pull requests to `main`.

## Project status

This educational project intentionally focuses on stopwatch behavior. It does
not save sessions, keep running after the app is closed, or publish a store build.

## License

Released under the [MIT License](LICENSE).

## Maintainer

Built and maintained by [Khaled Shahien](https://github.com/Khaled-shahien).
