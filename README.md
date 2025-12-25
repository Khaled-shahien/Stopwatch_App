# Stopwatch App

A modern, elegant stopwatch application built with Flutter. This app provides precise time tracking with a sleek, intuitive interface designed for both casual and professional use.

## 📱 Screenshots

<p align="center">
  <img src="screenshot/Screenshot_1.png" width="300" alt="Screenshot_1"/>
  <img src="screenshot/Screenshot_2.png" width="300" alt="Screenshot_2"/>

</p>

## 🌟 Features

- **Start Button**: Initiates the stopwatch to start counting
- **Stop Button**: Pauses the stopwatch when clicked
- **Reset Button**: Resets the stopwatch back to 00:00
- **Elapsed Time Display**: Shows time in a clear, easy-to-read format (MM:SS.hh)
- **Visual Progress Indicator**: Circular progress bar showing seconds progression
- **Hundredths Precision**: Accurate time tracking down to hundredths of a second
- **Modern UI**: Sleek dark theme with intuitive controls
- **Responsive Design**: Works seamlessly on all screen sizes

## 🛠️ Technologies & Packages

### Core Technologies
- **Flutter**: Cross-platform mobile development framework
- **Dart**: Programming language for Flutter

### Key Packages
- **flutter_lints**: Official linter rules for Flutter apps

## 🏗️ Architecture

The app follows a clean architecture with clear separation of concerns:

```
lib/
├── core/                          # App-wide constants and utilities
│   └── constants.dart            # App constants and color definitions
└── features/                     # Feature-based modules
    └── stopwatch/
        └── presentation/
            ├── screens/          # UI screens
            │   └── stopwatch_screen.dart
            └── widgets/          # Reusable UI components
                └── stopwatch_widgets.dart
```

## 🎨 UI/UX Design

### Color Palette
- **Primary Purple**: `#6C63FF` - Used for active elements and progress indicators
- **Error Red**: `#FF5252` - Used for stop button and error states
- **Dark Background**: `#1B202D` - Sleek dark theme background
- **Secondary Blue**: `#03DAC6` - Accent colors

### Typography
- **Monospace Font**: Used for time display for consistent character width
- **Large Readable Numbers**: 60px for main time, 30px for hundredths

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio or VS Code

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/your-username/stopwatch_app.git
   ```

2. Navigate to the project directory:
   ```bash
   cd stopwatch_app
   ```

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. Run the app:
   ```bash
   flutter run
   ```

## 📁 Project Structure

The app follows a feature-first architecture where functionality is organized by features:

```
lib/
├── core/
│   └── constants.dart           # App constants, colors, and values
└── features/
    └── stopwatch/
        └── presentation/
            ├── screens/
            │   └── stopwatch_screen.dart  # Main stopwatch UI and logic
            └── widgets/
                └── stopwatch_widgets.dart # Reusable UI components
```

## 📊 State Management

The app uses Flutter's built-in `StatefulWidget` for managing stopwatch state:
- `Stopwatch` instance for time tracking
- `Timer` for UI updates every 30 milliseconds
- `setState()` for UI refresh when stopwatch state changes

## 🧪 Testing

The app includes basic widget tests to ensure UI functionality:

To run tests:
```bash
flutter test
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgements

- [Flutter](https://flutter.dev/)
- [Material Design](https://material.io/)
- [Dart](https://dart.dev/)