import 'package:flutter/widgets.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../digital_wardrobe/data/wardrobe_api.dart';
import '../items_for_swap/models/item_for_swap.dart';
import 'models/user_profile.dart';

/// Satu pilihan chip (value, label) dari server.
typedef ChoiceOption = ({String value, String label});

/// Data form Edit Profil (GET /auth/profile/edit/).
class ProfileEditData {
  const ProfileEditData({
    required this.username,
    required this.displayName,
    required this.phoneNumber,
    required this.domicile,
    required this.domicileCode,
    required this.bio,
    required this.profilePicture,
    required this.styles,
    required this.clothingSizes,
    required this.shoeSizes,
    required this.styleChoices,
    required this.clothingSizeChoices,
    required this.shoeSizeChoices,
    this.bioMax = 300,
  });

  final String username;
  final String displayName;
  final String phoneNumber;
  final String domicile;
  final String domicileCode;
  final String bio;
  final String? profilePicture;
  final List<String> styles;
  final List<String> clothingSizes;
  final List<String> shoeSizes;
  final List<ChoiceOption> styleChoices;
  final List<ChoiceOption> clothingSizeChoices;
  final List<ChoiceOption> shoeSizeChoices;
  final int bioMax;

  factory ProfileEditData.fromJson(Map<String, dynamic> json) {
    List<String> strings(Object? value) => [
      for (final v in value as List? ?? const []) '$v',
    ];
    final choices = json['choices'] is Map
        ? Map<String, dynamic>.from(json['choices'] as Map)
        : const <String, dynamic>{};
    List<ChoiceOption> options(String key) => [
      for (final raw in choices[key] as List? ?? const [])
        if (raw is Map)
          (value: '${raw['value'] ?? ''}', label: '${raw['label'] ?? ''}'),
    ];
    final picture = json['profile_picture'];
    return ProfileEditData(
      username: '${json['username'] ?? ''}',
      displayName: '${json['display_name'] ?? ''}',
      phoneNumber: '${json['phone_number'] ?? ''}',
      domicile: '${json['domicile'] ?? ''}',
      domicileCode: '${json['domicile_code'] ?? ''}',
      bio: '${json['bio'] ?? ''}',
      profilePicture: picture is String && picture.isNotEmpty ? picture : null,
      styles: strings(json['preferred_styles']),
      clothingSizes: strings(json['preferred_clothing_sizes']),
      shoeSizes: strings(json['preferred_shoe_sizes']),
      styleChoices: options('styles'),
      clothingSizeChoices: options('clothing_sizes'),
      shoeSizeChoices: options('shoe_sizes'),
      bioMax: (json['bio_max'] as num?)?.toInt() ?? 300,
    );
  }
}

/// Profil publik (GET /auth/u/`username`/).
class PublicProfile {
  const PublicProfile({
    required this.profile,
    required this.isOwnProfile,
    required this.listings,
  });

  final UserProfile profile;
  final bool isOwnProfile;
  final List<ItemForSwap> listings;

  factory PublicProfile.fromJson(Map<String, dynamic> json) => PublicProfile(
    profile: UserProfile.fromJson(json),
    isOwnProfile: json['is_own_profile'] == true,
    listings: parseListings(json['swap_listings']),
  );

  static List<ItemForSwap> parseListings(Object? raw) => [
    for (final item in raw as List? ?? const [])
      if (item is Map) ItemForSwap.fromJson(Map<String, dynamic>.from(item)),
  ];
}

class AccountRepository {
  AccountRepository(this.api);

  factory AccountRepository.of(BuildContext context) =>
      AccountRepository(WardrobeApi(context.read<CookieRequest>()));

  final WardrobeApi api;

  Future<ProfileEditData> fetchEditForm() async =>
      ProfileEditData.fromJson(_map(await api.get('/auth/profile/edit/')));

  /// Simpan Edit Profil. Pilihan chip dikirim sebagai "a,b" per field.
  Future<String> saveProfile({
    required String displayName,
    required String phoneNumber,
    required String domicileCode,
    required String bio,
    required Iterable<String> styles,
    required Iterable<String> clothingSizes,
    required Iterable<String> shoeSizes,
    UploadFile? picture,
  }) async {
    final data = await api.sendMultipart(
      'POST',
      '/auth/profile/edit/',
      fields: {
        'display_name': displayName,
        'phone_number': phoneNumber,
        'domicile_code': domicileCode,
        'bio': bio,
        'preferred_styles': styles.join(','),
        'preferred_clothing_sizes': clothingSizes.join(','),
        'preferred_shoe_sizes': shoeSizes.join(','),
      },
      file: picture,
    );
    return '${_map(data)['message'] ?? 'Profil berhasil diperbarui.'}';
  }

  Future<String> changePassword({
    required String oldPassword,
    required String newPassword1,
    required String newPassword2,
  }) async {
    final data = await api.sendMultipart(
      'POST',
      '/auth/password/',
      fields: {
        'old_password': oldPassword,
        'new_password1': newPassword1,
        'new_password2': newPassword2,
      },
    );
    return '${_map(data)['message'] ?? 'Password berhasil diganti.'}';
  }

  Future<String> deleteAccount() async {
    final data = await api.sendMultipart('POST', '/auth/delete/', fields: {});
    return '${_map(data)['message'] ?? 'Akunmu telah berhasil dihapus.'}';
  }

  Future<PublicProfile> fetchPublicProfile(String username) async =>
      PublicProfile.fromJson(
        _map(await api.get('/auth/u/${Uri.encodeComponent(username)}/')),
      );

  Future<List<ItemForSwap>> fetchMyListings() async =>
      PublicProfile.parseListings(
        _map(await api.get('/auth/profile/listings/'))['swap_listings'],
      );

  static Map<String, dynamic> _map(Object? data) {
    if (data is! Map) {
      throw const FormatException('Format data akun tidak valid.');
    }
    return Map<String, dynamic>.from(data);
  }
}
