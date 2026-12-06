import '../digital_wardrobe/data/wardrobe_api.dart';
import 'onboarding_data.dart';

/// Endpoint onboarding di Django (home/api_urls.py).
class OnboardingRepository {
  OnboardingRepository(this.api);

  final WardrobeApi api;

  static const _base = '/api/home/onboarding/';

  /// Data profil untuk mengisi form. Server sekaligus menandai onboarding
  /// sudah ditampilkan (sama dengan login pertama di website).
  Future<OnboardingProfile> fetch() async {
    final data = await api.get(_base);
    return OnboardingProfile.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// Langkah "Set Up Profil". Foto hanya dikirim kalau user memilih foto baru.
  Future<OnboardingProfile> saveProfile({
    required String displayName,
    required String bio,
    required List<String> styles,
    UploadFile? picture,
  }) async {
    final data = await api.sendMultipart(
      'POST',
      '${_base}profile/',
      fields: {
        'display_name': displayName,
        'bio': bio,
        'preferred_styles': styles.join(','),
      },
      file: picture,
    );
    return OnboardingProfile.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// Langkah "Preferensi Ukuran". Mengembalikan pesan sukses dari server.
  Future<String> saveSizes({
    required List<String> clothingSizes,
    required List<int> shoeSizes,
  }) async {
    final data = await api.sendJson('POST', '${_base}sizes/', {
      'preferred_clothing_sizes': clothingSizes,
      'preferred_shoe_sizes': shoeSizes,
    });
    return data is Map ? '${data['message'] ?? ''}' : '';
  }

  /// Tombol "Lewati".
  Future<void> skip() => api.sendJson('POST', '${_base}skip/', const {});
}
