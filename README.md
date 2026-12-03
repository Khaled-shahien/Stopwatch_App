# Stopwatch App

Stopwatch App is a focused Flutter exercise in timer state, responsive layout,
and clear interaction feedback. It provides start, pause, resume, and reset
controls in a compact mobile interface.

## Screenshots

Captured from the running app on Android.

| Ready | Running |
|:---:|:---:|
| <img src="docs/screenshots/01-ready.png" width="200" alt="Stopwatch ready state"> | <img src="docs/screenshots/02-running.png" width="200" alt="Stopwatch running state"> |

## Features

- Accurate elapsed-time presentation
- Start, pause, resume, and reset interactions
- Button state and visual feedback
- Responsive layout built from reusable stopwatch widgets

## Tech stack

- Flutter 3.50 with the `material_ui` package
- `google_fonts` for typography
- `flutter_test` for widget tests
- GitHub Actions for formatting, analysis, and tests

## Architecture

```text
lib/
├── core/constants.dart
├── features/stopwatch/presentation/
│   ├── screens/
│   └── widgets/
└── main.dart
```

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

A widget test covers the core screen behavior. GitHub Actions repeats
formatting, analysis, and tests on pull requests to `main`.

## Project status

This educational project intentionally focuses on stopwatch behavior. It does
not persist sessions, record laps, or publish a store build.

## License

Released under the [MIT License](LICENSE).

## Maintainer

Built and maintained by [Khaled Shahien](https://github.com/Khaled-shahien).
