/// Pilihan & data onboarding, sama dengan accounts/models.py dan home/views.py di Django.
class OnboardingChoices {
  /// STYLE_CHOICES: (nilai yang dikirim ke server, label di chip).
  static const styles = <(String, String)>[
    ('casual', 'Casual'),
    ('korean', 'Korean'),
    ('streetwear', 'Streetwear'),
    ('minimalist', 'Minimalist'),
    ('y2k', 'Y2K'),
    ('vintage', 'Vintage'),
    ('formal', 'Formal'),
    ('coquette', 'Coquette'),
    ('sporty', 'Sporty'),
    ('old_money', 'Old Money'),
    ('grunge', 'Grunge'),
    ('chic', 'Chic'),
    ('preppy', 'Preppy'),
    ('bohemian', 'Bohemian'),
  ];

  /// CLOTHING_SIZE_CHOICES
  static const clothingSizes = ['XXS', 'XS', 'S', 'M', 'L', 'XL', 'XXL'];

  /// SHOE_SIZE_CHOICES: 35 sampai 48 (standar EU).
  static final shoeSizes = [for (var size = 35; size <= 48; size++) size];

  /// WELCOME_POINTS di home/views.py
  static const welcomePoints = [
    'Pakai lagi, bagi cerita baru',
    'Tukar pakaian, bukan jual-beli',
  ];
}

/// Profil yang tersimpan di server (respons /api/home/onboarding/).
class OnboardingProfile {
  const OnboardingProfile({
    required this.username,
    this.displayName = '',
    this.bio = '',
    this.pictureUrl,
    this.styles = const [],
    this.clothingSizes = const [],
    this.shoeSizes = const [],
  });

  final String username;
  final String displayName;
  final String bio;
  final String? pictureUrl;
  final List<String> styles;
  final List<String> clothingSizes;
  final List<int> shoeSizes;

  /// Huruf di avatar: {{ user.username|first|upper }}
  String get initial => username.isEmpty ? '' : username[0].toUpperCase();

  factory OnboardingProfile.fromJson(Map<String, dynamic> json) {
    List<String> texts(String key) => [
      for (final value in (json[key] as List? ?? const [])) '$value',
    ];
    final picture = json['profile_picture'];
    return OnboardingProfile(
      username: '${json['username'] ?? ''}',
      displayName: '${json['display_name'] ?? ''}',
      bio: '${json['bio'] ?? ''}',
      pictureUrl: picture is String && picture.isNotEmpty ? picture : null,
      styles: texts('preferred_styles'),
      clothingSizes: texts('preferred_clothing_sizes'),
      shoeSizes: [
        for (final size in texts('preferred_shoe_sizes'))
          if (int.tryParse(size) != null) int.parse(size),
      ],
    );
  }
}
