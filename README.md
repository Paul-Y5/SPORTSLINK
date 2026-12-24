# 📱 SPORTSLINK Mobile

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev/)

Flutter mobile app for sports field booking and match scheduling.

## Getting Started

### Prerequisites
- Flutter SDK 3.x
- Android Studio / Xcode
- A running SPORTSLINK backend API (kept in a separate private repository)

### Installation

```bash
git clone https://github.com/Paul-Y5/SPORTSLINK.git
cd SPORTSLINK

# Get dependencies
flutter pub get

# Run app
flutter run
```

### API address

Set when building or running; the default is in `lib/config.dart`.

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000   # Android emulator
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

## Screens

The five areas of the bottom bar, and what opens from them:

| Area | What it does |
|------|--------------|
| Início | Next booking or match, open matches, weather at the user's position |
| Campos | List and map of fields, search, field details, booking, adding a public field |
| Partidas | Open matches and the user's own; create, join and leave |
| Reservas | Upcoming, past and cancelled bookings |
| Perfil | Level, friends, profile form, settings |

## Code structure

| Folder in `lib/` | Contents |
|------------------|----------|
| `controllers/` | Shared state: session, position, current tab |
| `models/` | What the API returns |
| `screens/` | One file per screen |
| `services/` | API requests and tokens |
| `styles/` | Colours, shapes and sizes |
| `utils/` | Dates, prices, free hours, weather |
| `widgets/` | Cards, map, form, and the loading, empty and error states |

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
