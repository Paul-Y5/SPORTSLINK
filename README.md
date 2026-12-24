# 📱 SPORTSLINK Mobile

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev/)

Flutter mobile app for sports field booking and match scheduling.

## Getting Started

### Prerequisites
- Flutter SDK 3.x
- Android Studio / Xcode
- Running backend API (see [sportslink-backend](../sportslink-backend/))

### Installation

```bash
cd sportslink-mobile

# Get dependencies
flutter pub get

# Run app
flutter run
```

### Configure API URL

Edit `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'http://10.0.2.2:8000';  // Android emulator
// static const String baseUrl = 'http://localhost:8000';  // iOS simulator
// static const String baseUrl = 'https://your-api.railway.app';  // Production
```

## Architecture

```
lib/
├── main.dart              # App entry point
├── controllers/           # State management
│   └── user_provider.dart
├── models/                # Data models
├── screens/               # UI screens
│   ├── login_page.dart
│   ├── home_page.dart
│   └── ...
└── services/              # API communication
    ├── api_service.dart   # HTTP client
    └── auth_service.dart  # JWT management
```

## 🔐 Authentication

The app uses JWT tokens stored securely:
- Access token (15 min expiry)
- Refresh token (7 days expiry)
- Auto-refresh on expiry

## 📱 Screens

| Screen | Description |
|--------|-------------|
| `LoginPage` | Login/Register with tabs |
| `HomePage` | Main dashboard |
| `FieldsPage` | Browse sports fields |
| `MatchesPage` | View and join matches |
| `ProfilePage` | User settings |

## Testing

```bash
# Run all tests
flutter test

# With coverage
flutter test --coverage
```

## Build

```bash
# Android APK
flutter build apk --release

# iOS
flutter build ios --release
```

## License

MIT © Paulo Cunha, Rafael Ferreira, Diogo Duarte and Tomás Hilário
