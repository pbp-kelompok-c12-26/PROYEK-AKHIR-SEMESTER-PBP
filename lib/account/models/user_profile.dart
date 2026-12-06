/// Data halaman Profil Saya dari endpoint GET /auth/profile/.
class UserProfile {
  const UserProfile({
    required this.username,
    required this.name,
    required this.domicile,
    required this.bio,
    required this.profilePicture,
    required this.dateJoined,
    required this.styles,
    required this.clothingSizes,
    required this.shoeSizes,
    required this.wardrobeCount,
    required this.swapCount,
    required this.completedSwapCount,
    required this.likesReceivedCount,
  });

  final String username;
  final String name;
  final String domicile;
  final String bio;
  final String? profilePicture;
  final DateTime? dateJoined;
  final List<String> styles;
  final List<String> clothingSizes;
  final List<String> shoeSizes;
  final int wardrobeCount;
  final int swapCount;
  final int completedSwapCount;
  final int likesReceivedCount;

  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// "Desember 2026", sama dengan filter date:"F Y" di template web.
  String? get joinedLabel {
    final date = dateJoined?.toLocal();
    if (date == null) return null;
    return '${_months[date.month - 1]} ${date.year}';
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>? ?? const {};
    List<String> strings(Object? value) =>
        (value as List<dynamic>? ?? const []).map((v) => '$v').toList();
    int count(String key) => (stats[key] as num?)?.toInt() ?? 0;
    final username = '${json['username'] ?? ''}';
    final picture = json['profile_picture'];

    return UserProfile(
      username: username,
      name: '${json['display_name'] ?? username}',
      domicile: '${json['domicile'] ?? ''}',
      bio: '${json['bio'] ?? ''}',
      profilePicture: picture is String && picture.isNotEmpty ? picture : null,
      dateJoined: DateTime.tryParse('${json['date_joined'] ?? ''}'),
      styles: strings(json['preferred_styles']),
      clothingSizes: strings(json['preferred_clothing_sizes']),
      shoeSizes: strings(json['preferred_shoe_sizes']),
      wardrobeCount: count('wardrobe_count'),
      swapCount: count('swap_count'),
      completedSwapCount: count('completed_swap_count'),
      likesReceivedCount: count('likes_received_count'),
    );
  }
}
