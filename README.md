<div align="center">

# Stopwatch App

A simple Flutter stopwatch application with precise start, stop, and reset controls.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)](LICENSE)
[![CI](https://github.com/Khaled-shahien/Stopwatch_App/actions/workflows/flutter-ci.yml/badge.svg)](https://github.com/Khaled-shahien/Stopwatch_App/actions)

[Download](#download) * [Features](#features) *
[Architecture](#architecture) * [Getting Started](#getting-started)

</div>

---

## About
Stopwatch App is a lightweight Flutter application for accurate elapsed-time tracking. It is built for users who need a clean, responsive stopwatch with simple controls, hundredths precision, and a modern dark interface.

## Features
| Feature | Description |
|---------|-------------|
| Start | Starts elapsed-time tracking with a prominent play control. |
| Stop | Pauses the stopwatch without clearing the current elapsed time. |
| Reset | Resets the stopwatch back to `00:00.00`. |
| Hundredths precision | Displays minutes, seconds, and hundredths of a second. |
| Circular progress | Shows current seconds progress with a circular indicator. |
| Responsive dark UI | Uses a clean Material dark theme that adapts across screen sizes. |

## Architecture
The app uses a feature-first Flutter structure. Shared constants live under `core/`, while stopwatch-specific UI lives under `features/stopwatch/presentation/`.

Project structure:

```text
lib/
|-- core/
|   `-- constants.dart
|-- features/
|   `-- stopwatch/
|       `-- presentation/
|           |-- screens/
|           |   `-- stopwatch_screen.dart
|           `-- widgets/
|               `-- stopwatch_widgets.dart
`-- main.dart
```

## Tech Stack
| Technology | Usage |
|------------|-------|
| Flutter | Cross-platform UI framework |
| Dart | Application language |
| Material | Core UI components and theming |
| StatefulWidget | Local stopwatch state and timer updates |
| google_fonts | Typography support |
| cupertino_icons | iOS-style icon font |
| flutter_lints | Static analysis and lint rules |

## Screenshots
| Stopwatch | Running | Additional |
|-----------|---------|------------|
| ![](screenshot/Screenshot_1.png) | ![](screenshot/Screenshot_2.png) | |

## Getting Started

### Prerequisites
- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/Khaled-shahien/Stopwatch_App.git
   ```
2. Navigate to the project directory:
   ```bash
   cd Stopwatch_App
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```

### Environment Setup
This app does not require environment variables for its current stopwatch features. A safe template is included for future integrations:

```bash
cp .env.example .env
```

Fill in only the values your local setup needs, and never commit `.env`.

## Download
[![Download APK](https://img.shields.io/badge/Download-APK-green?style=for-the-badge&logo=android)](../../releases/latest)

## Contributing
See [CONTRIBUTING.md](CONTRIBUTING.md)

## License
This project is licensed under the MIT License - see [LICENSE](LICENSE) for details.
