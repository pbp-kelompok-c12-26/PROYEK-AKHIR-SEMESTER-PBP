/// Alamat backend Django SwapDrobe (HTTPS production).
///
/// Diisi dari --dart-define=API_URL (workflow release memakai secret API_URL).
/// Default: website PWS. Untuk Django lokal, mis.
///   flutter run --dart-define=API_URL=http://10.0.2.2:8000   (emulator Android)
///   flutter run -d chrome --dart-define=API_URL=http://localhost:8000
const String baseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://stephanie-revalina-swapdrobe.pws.cs.ui.ac.id',
);

/// Bentuk URL endpoint, mis. apiUrl('/auth/login/').
String apiUrl(String path) => '$baseUrl$path';
