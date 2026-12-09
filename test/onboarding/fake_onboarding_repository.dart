import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/onboarding/onboarding_data.dart';
import 'package:swapdrobe_mobile/onboarding/onboarding_repository.dart';
import 'package:swapdrobe_mobile/services/auth_state.dart';

/// Repository palsu: menyimpan data di memori, tanpa server.
class FakeOnboardingRepository extends OnboardingRepository {
  FakeOnboardingRepository({
    this.profile = const OnboardingProfile(
      username: 'fanny',
      displayName: 'fanny',
    ),
  }) : super(WardrobeApi(AuthState()));

  OnboardingProfile profile;
  ApiException? profileError;

  Map<String, Object?>? sentProfile;
  Map<String, Object?>? sentSizes;
  bool skipped = false;

  @override
  Future<OnboardingProfile> fetch() async => profile;

  @override
  Future<OnboardingProfile> saveProfile({
    required String displayName,
    required String bio,
    required List<String> styles,
    UploadFile? picture,
  }) async {
    if (profileError != null) throw profileError!;
    sentProfile = {
      'display_name': displayName,
      'bio': bio,
      'preferred_styles': styles,
    };
    profile = OnboardingProfile(
      username: profile.username,
      displayName: displayName,
      bio: bio,
      styles: styles,
      clothingSizes: profile.clothingSizes,
      shoeSizes: profile.shoeSizes,
    );
    return profile;
  }

  @override
  Future<String> saveSizes({
    required List<String> clothingSizes,
    required List<int> shoeSizes,
  }) async {
    sentSizes = {
      'preferred_clothing_sizes': clothingSizes,
      'preferred_shoe_sizes': shoeSizes,
    };
    return 'Profilmu sudah siap, ${profile.displayName}! Selamat menjelajah.';
  }

  @override
  Future<void> skip() async => skipped = true;
}
