/// Address of the backend, without a trailing slash. Set it when building:
/// `flutter run --dart-define=API_BASE_URL=https://api.example.com`
///
/// The default works on this computer, and on a phone or emulator connected by USB after
/// `adb reverse tcp:8000 tcp:8000`.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);
