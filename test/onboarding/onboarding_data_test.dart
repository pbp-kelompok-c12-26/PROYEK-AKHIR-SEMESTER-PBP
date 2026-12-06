import 'package:flutter_test/flutter_test.dart';
import 'package:swapdrobe_mobile/onboarding/onboarding_data.dart';

void main() {
  test('OnboardingProfile.fromJson membaca respons /api/home/onboarding/', () {
    final profile = OnboardingProfile.fromJson({
      'username': 'fanny',
      'display_name': 'Fanny',
      'bio': 'Suka gaya kasual.',
      'profile_picture': 'https://contoh.id/media/profile_pictures/a.png',
      'preferred_styles': ['casual', 'y2k'],
      'preferred_clothing_sizes': ['S', 'M'],
      'preferred_shoe_sizes': [38, 39],
    });
    expect(profile.initial, 'F');
    expect(profile.displayName, 'Fanny');
    expect(profile.pictureUrl, endsWith('a.png'));
    expect(profile.styles, ['casual', 'y2k']);
    expect(profile.clothingSizes, ['S', 'M']);
    expect(profile.shoeSizes, [38, 39]);
  });

  test('Foto kosong dan daftar kosong aman dibaca', () {
    final profile = OnboardingProfile.fromJson({
      'username': 'budi',
      'profile_picture': null,
    });
    expect(profile.pictureUrl, isNull);
    expect(profile.styles, isEmpty);
    expect(profile.shoeSizes, isEmpty);
  });

  test('Pilihan sama dengan accounts/models.py', () {
    expect(OnboardingChoices.styles, hasLength(14));
    expect(OnboardingChoices.styles.first, ('casual', 'Casual'));
    expect(OnboardingChoices.clothingSizes, [
      'XXS',
      'XS',
      'S',
      'M',
      'L',
      'XL',
      'XXL',
    ]);
    expect(OnboardingChoices.shoeSizes.first, 35);
    expect(OnboardingChoices.shoeSizes.last, 48);
  });
}
