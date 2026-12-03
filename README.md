# Stopwatch App

Stopwatch App is a focused Flutter exercise in timer state, responsive layout,
and clear interaction feedback. It provides start, pause, resume, and reset
controls in a compact mobile interface.

## Interface

<p align="center">
  <img src="screenshot/Screenshot_1.png" width="36%" alt="Stopwatch ready state">
  <img src="screenshot/Screenshot_2.png" width="36%" alt="Stopwatch running state">
</p>

## What it demonstrates

- Accurate elapsed-time presentation
- Start, pause, resume, and reset interactions
- Button state and visual feedback
- Responsive Flutter layout and reusable stopwatch widgets
- A widget test for the core screen behavior

```text
lib/
├── core/constants.dart
├── features/stopwatch/presentation/
│   ├── screens/
│   └── widgets/
└── main.dart
```

## Run locally

```bash
git clone https://github.com/Khaled-shahien/Stopwatch_App.git
cd Stopwatch_App
flutter pub get
flutter run
```

## Quality checks

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
```

The current widget test passes, and GitHub Actions repeats formatting, analysis,
and tests on pull requests to `main`.

## Scope

This educational project intentionally focuses on stopwatch behavior. It does
not persist sessions, record laps, or publish a store build.

## License

Released under the [MIT License](LICENSE).

## Maintainer

Built and maintained by [Khaled Shahien](https://github.com/Khaled-shahien).
