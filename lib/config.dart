/// Alamat backend Django SwapDrobe.
///
/// Default: website PWS. Untuk Django lokal, jalankan dengan --dart-define, mis.
///   flutter run --dart-define=BASE_URL=http://10.0.2.2:8000   (emulator Android)
///   flutter run -d chrome --dart-define=BASE_URL=http://localhost:8000
const String baseUrl = String.fromEnvironment(
  'BASE_URL',
  defaultValue: 'https://stephanie-revalina-swapdrobe.pws.cs.ui.ac.id',
);

/// Bentuk URL endpoint, mis. apiUrl('/auth/login/').
String apiUrl(String path) => '$baseUrl$path';
