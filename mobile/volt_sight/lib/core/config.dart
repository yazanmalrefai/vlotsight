/// Where the backend API runs.
///
/// Default is the Android emulator address of the PC (`10.0.2.2`).
/// For a real phone, run with:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:5254
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:5254',
);
