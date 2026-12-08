import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/logic/wardrobe_logic.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';
import '../../items_for_swap/repositories/items_for_swap_repository.dart';
import '../../outfit_calendar/session.dart';
import '../../screens/login.dart';
import '../../widgets/location_input.dart';
import '../account_repository.dart';
import '../account_theme.dart';
import '../../theme/pink_theme.dart';
import '../../widgets/site_footer.dart';
import '../../widgets/site_header.dart';

/// Tab pengaturan akun (.acc-settings-tab).
enum AccountSettingsTab { profile, security }

/// Buka "Edit Profil Kamu". Mengembalikan pesan sukses (atau null).
Future<String?> openAccountSettings(
  BuildContext context, {
  AccountSettingsTab tab = AccountSettingsTab.profile,
}) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute<String>(
      builder: (_) =>
          WardrobeTheme(child: AccountSettingsScreen(initialTab: tab)),
    ),
  );
}

/// Warna tambahan halaman pengaturan (accounts.css & components.css).
class _Set {
  _Set._();

  static const pink = Color(0xFFD788B2); // --sw-pink
  static const forest = Color(0xFF40794C); // --sw-forest
  static const inputFill = Color(0xFFF8F3FA); // .sw-input
  static const chip = Color(0xFFF6EEF8); // .acc-settings .sw-chip
  static const placeholder = Color(0x9956546A); // slate 60%

  /// Garis tipis pink (border-color rgb(215 136 178 / .3)).
  static Color pinkLine([double alpha = 0.3]) => pink.withValues(alpha: alpha);

  /// Bayangan tipis (shadow-sm).
  static final softShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      offset: const Offset(0, 1),
      blurRadius: 2,
    ),
  ];
}

/// templates/accounts/profile_edit.html + change_password.html
class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({
    this.initialTab = AccountSettingsTab.profile,
    this.repository,
    super.key,
  });

  final AccountSettingsTab initialTab;
  final AccountRepository? repository;

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  late AccountSettingsTab _tab = widget.initialTab;
  late final AccountRepository _repo =
      widget.repository ?? AccountRepository.of(context);

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= 640;
    return Scaffold(
      backgroundColor: context.sw.page(WdColors.cream),
      appBar: const SiteHeader(),
      body: ListView(
        padding: EdgeInsets.only(top: sm ? 40 : 32),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sm ? 24 : 16),
            child: Center(
              // .acc-settings: max-width 72rem.
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1152),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SettingsHead(
                      tab: _tab,
                      onTab: (tab) => setState(() => _tab = tab),
                    ),
                    const SizedBox(height: 20),
                    if (_tab == AccountSettingsTab.profile)
                      _ProfileForm(repo: _repo)
                    else
                      _SecurityForm(repo: _repo),
                  ],
                ),
              ),
            ),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bagian tampilan yang dipakai kedua tab
// ---------------------------------------------------------------------------

/// Judul "Edit Profil Kamu" + tab garis bawah (.acc-settings__head).
class _SettingsHead extends StatelessWidget {
  const _SettingsHead({required this.tab, required this.onTab});

  final AccountSettingsTab tab;
  final ValueChanged<AccountSettingsTab> onTab;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= 640;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PENGATURAN AKUN',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: sm ? 12 : 11,
            fontWeight: FontWeight.w600,
            letterSpacing: (sm ? 12 : 11) * 0.28,
            color: AccColors.berry,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Edit Profil Kamu',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: sm ? 36 : 30,
            fontWeight: FontWeight.w800,
            letterSpacing: (sm ? 36 : 30) * -0.025,
            color: AccColors.navy,
          ),
        ),
        const SizedBox(height: 16),
        // .acc-settings__tabs: garis bawah pink tipis selebar halaman.
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: _Set.pinkLine())),
          ),
          child: Wrap(
            spacing: 28,
            children: [
              _TabLink(
                label: 'Informasi Profil',
                active: tab == AccountSettingsTab.profile,
                onTap: () => onTab(AccountSettingsTab.profile),
              ),
              _TabLink(
                label: 'Keamanan Akun',
                active: tab == AccountSettingsTab.security,
                onTap: () => onTab(AccountSettingsTab.security),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Satu tab teks; tab aktif berwarna berry dengan garis gradasi di bawahnya.
class _TabLink extends StatelessWidget {
  const _TabLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= 640;
    return Semantics(
      selected: active,
      button: true,
      child: InkWell(
        onTap: active ? null : onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: sm ? 18 : 16,
                  fontWeight: FontWeight.w700,
                  color: active
                      ? AccColors.berry
                      : AccColors.slate.withValues(alpha: 0.8),
                ),
              ),
            ),
            if (active)
              // .acc-settings-tab__bar
              Positioned(
                left: 0,
                right: 0,
                bottom: -1,
                height: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: const LinearGradient(
                      colors: [AccColors.berry, _Set.pink, AccColors.plum],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kontainer gradasi berry-ungu berisi info, kartu form, dan tombol
/// (.acc-hero + .acc-settings__grid, jarak antarbagian 1.25rem).
class _SettingsHero extends StatelessWidget {
  const _SettingsHero({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final padding = width >= 1024 ? 32.0 : (width >= 640 ? 28.0 : 20.0);
    final radius = BorderRadius.circular(32);
    return Container(
      decoration: BoxDecoration(
        gradient: AccGradients.profileHero,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AccColors.navy.withValues(alpha: 0.45),
            offset: const Offset(0, 20),
            blurRadius: 48,
            spreadRadius: -20,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            const Positioned.fill(child: HoloBackground()),
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const SizedBox(height: 20),
                    children[i],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kotak info putih dengan badge "i" (.acc-infobox).
class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= 640;
    return Container(
      padding: EdgeInsets.all(sm ? 20 : 16),
      decoration: BoxDecoration(
        color: context.sw.surface(AccColors.white.withValues(alpha: 0.95)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AccColors.white.withValues(alpha: 0.4)),
        boxShadow: _Set.softShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: AccColors.blush,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              size: 16,
              color: AccColors.berry,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _text(12, FontWeight.w800, AccColors.berry)),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: _text(12, FontWeight.w400, AccColors.slate, 1.625),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu form putih (.acc-form-card): padding 1.5rem, 2rem mulai 640px.
class _FormCard extends StatelessWidget {
  const _FormCard({required this.children, required this.gap});

  final List<Widget> children;

  /// Jarak antarbagian: 1.75rem (profil) atau 1.5rem (password).
  final double gap;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= 640;
    return Container(
      padding: EdgeInsets.all(sm ? 32 : 24),
      decoration: BoxDecoration(
        color: context.sw.surface(AccColors.white),
        borderRadius: BorderRadius.circular(24),
        boxShadow: _Set.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Judul kartu (.acc-form-card__title) + subjudul opsional.
class _CardTitle extends StatelessWidget {
  const _CardTitle(this.title, {this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= 640;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _text(sm ? 20 : 18, FontWeight.w800)),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: _text(12, FontWeight.w400, AccColors.slate)),
        ],
      ],
    );
  }
}

/// Kotak error di atas form (.acc-form-alert).
class _Alert extends StatelessWidget {
  const _Alert({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AccColors.blush,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AccColors.berry.withValues(alpha: 0.3)),
      ),
      child: Text(message, style: _text(12, FontWeight.w600, AccColors.berry)),
    );
  }
}

/// Baris tombol Batal (transparan) & Simpan perubahan (putih) di dalam hero
/// (.acc-form-actions, .acc-btn--cancel, .acc-btn--save).
class _FormButtons extends StatelessWidget {
  const _FormButtons({required this.saving, required this.onSave});

  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(999),
    );
    const padding = EdgeInsets.symmetric(horizontal: 24);
    final textStyle = _text(14, FontWeight.w700);
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 12,
      runSpacing: 12,
      children: [
        TextButton(
          onPressed: saving ? null : () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: padding,
            backgroundColor: AccColors.white.withValues(alpha: 0.2),
            foregroundColor: AccColors.white,
            textStyle: textStyle,
            shape: shape.copyWith(
              side: BorderSide(color: AccColors.white.withValues(alpha: 0.4)),
            ),
          ),
          child: const Text('Batal'),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: AccColors.navy.withValues(alpha: 0.45),
                offset: const Offset(0, 6),
                blurRadius: 16,
                spreadRadius: -6,
              ),
            ],
          ),
          child: TextButton(
            onPressed: saving ? null : onSave,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: padding,
              backgroundColor: AccColors.white,
              disabledBackgroundColor: AccColors.white.withValues(alpha: 0.8),
              foregroundColor: AccColors.berry,
              textStyle: textStyle,
              shape: shape,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (saving)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AccColors.berry,
                    ),
                  )
                else
                  const Icon(Icons.check_rounded, size: 16),
                const SizedBox(width: 8),
                // Flexible: di layar sangat sempit teks boleh turun baris.
                const Flexible(
                  child: Text('Simpan perubahan', textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Gaya input .sw-input: latar #F8F3FA, garis pink tipis, radius 12,
/// saat fokus garis berry. Tinggi 44 (.sw-input--line).
InputDecoration _inputDecoration({String? hint, bool hasError = false}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: _text(14, FontWeight.w400, _Set.placeholder),
    isDense: true,
    filled: true,
    fillColor: _Set.inputFill,
    counterText: '',
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: border(hasError ? AccColors.berry : _Set.pinkLine()),
    enabledBorder: border(hasError ? AccColors.berry : _Set.pinkLine()),
    focusedBorder: border(AccColors.berry, 1.5),
  );
}

/// TextStyle Poppins singkat untuk halaman ini.
TextStyle _text(
  double size,
  FontWeight weight, [
  Color color = AccColors.navy,
  double? height,
]) => TextStyle(
  fontFamily: 'Poppins',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
);

/// Label kolom (.acc-field-label), tanda * berwarna berry.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label, {this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: label,
        children: [
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: AccColors.berry),
            ),
        ],
      ),
      style: _text(12, FontWeight.w700),
    );
  }
}

/// Teks bantuan kecil di bawah input (.acc-field-hint).
class _Hint extends StatelessWidget {
  const _Hint(this.text, {this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: isError
            ? _text(11, FontWeight.w600, AccColors.berry)
            : _text(11, FontWeight.w400, AccColors.slate),
      ),
    );
  }
}

/// Pesan error di bawah kolom (.acc-error).
class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(message, style: _text(12, FontWeight.w600, AccColors.berry)),
    );
  }
}

/// Grid chip pilihan versi Holo Berry (.acc-settings .sw-chip):
/// chip ungu muda, yang dipilih bergradasi berry-ungu dengan teks putih.
class _ChipGrid extends StatelessWidget {
  const _ChipGrid({
    required this.options,
    required this.selected,
    required this.onToggle,
    required this.columns,
    this.compact = false,
  });

  /// (nilai, label)
  final List<(String, String)> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final int columns;

  /// .sw-chip--compact (tinggi 40); selain itu .sw-chip--wrap (min 40,
  /// teks boleh dua baris).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (value, label) in options)
              SizedBox(
                width: width,
                child: _Chip(
                  label: label,
                  selected: selected.contains(value),
                  compact: compact,
                  onTap: () => onToggle(value),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Semantics(
      checked: selected,
      button: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          color: selected ? null : _Set.chip,
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0, .52, 1],
                  colors: [
                    Color(0xFFAF3F5F),
                    Color(0xFFC65A86),
                    Color(0xFF8F86D6),
                  ],
                )
              : null,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AccColors.berry.withValues(alpha: 0.55),
                    offset: const Offset(0, 6),
                    blurRadius: 14,
                    spreadRadius: -6,
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            // :hover -> #EDDFEE
            hoverColor: selected ? null : AccColors.blush,
            child: Container(
              height: compact ? 40 : null,
              constraints: compact ? null : const BoxConstraints(minHeight: 40),
              padding: EdgeInsets.symmetric(
                horizontal: 8,
                vertical: compact ? 0 : 6,
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: _text(
                  14,
                  FontWeight.w600,
                  selected
                      ? AccColors.white
                      : AccColors.navy.withValues(alpha: 0.8),
                  1.25,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Informasi Profil
// ---------------------------------------------------------------------------

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({required this.repo});

  final AccountRepository repo;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _bio = TextEditingController();

  ProfileEditData? _data;
  String? _loadError;
  bool _saving = false;
  String? _alert;
  Map<String, String> _errors = const {};

  String _domicileCode = '';
  final _styles = <String>{};
  final _clothingSizes = <String>{};
  final _shoeSizes = <String>{};

  Uint8List? _pictureBytes;
  String? _pictureName;
  String? _pictureMime;

  List<WilayahLocation> _locations = const [];
  bool _loadingLocations = true;
  String? _locationsError;

  @override
  void initState() {
    super.initState();
    _bio.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
      _loadLocations();
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final data = await widget.repo.fetchEditForm();
      if (!mounted) return;
      setState(() {
        _data = data;
        _name.text = data.displayName;
        _phone.text = data.phoneNumber;
        _bio.text = data.bio;
        _domicileCode = data.domicileCode;
        _styles
          ..clear()
          ..addAll(data.styles);
        _clothingSizes
          ..clear()
          ..addAll(data.clothingSizes);
        _shoeSizes
          ..clear()
          ..addAll(data.shoeSizes);
      });
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      if (mounted) setState(() => _loadError = friendlyError(error));
    }
  }

  Future<void> _loadLocations() async {
    setState(() {
      _loadingLocations = true;
      _locationsError = null;
    });
    try {
      final locations = await ItemsForSwapRepository(
        WardrobeApi(context.read<CookieRequest>()),
      ).fetchLocations();
      if (mounted) setState(() => _locations = locations);
    } catch (_) {
      if (mounted) setState(() => _locationsError = locationsErrorMessage);
    } finally {
      if (mounted) setState(() => _loadingLocations = false);
    }
  }

  Future<void> _pickPicture() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pictureBytes = bytes;
        _pictureName = file.name;
        _pictureMime =
            imageMimeFor(file.name, file.mimeType) ??
            file.mimeType ??
            'application/octet-stream';
      });
    } on PlatformException {
      if (mounted) {
        showWardrobeToast(
          context,
          'Tidak bisa membuka galeri. Periksa izin aplikasi.',
        );
      }
    }
  }

  Future<void> _save() async {
    final errors = <String, String>{
      if (_phone.text.trim().isEmpty) 'phone_number': 'Wajib diisi.',
      if (_domicileCode.isEmpty)
        'domicile_code': 'Pilih lokasi dari daftar rekomendasi.',
    };
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _alert = null;
      });
      return;
    }
    setState(() {
      _saving = true;
      _alert = null;
      _errors = const {};
    });
    final navigator = Navigator.of(context);
    try {
      final bytes = _pictureBytes;
      final message = await widget.repo.saveProfile(
        displayName: _name.text.trim(),
        phoneNumber: _phone.text.trim(),
        domicileCode: _domicileCode,
        bio: _bio.text,
        styles: _styles,
        clothingSizes: _clothingSizes,
        shoeSizes: _shoeSizes,
        picture: bytes == null
            ? null
            : UploadFile(
                field: 'profile_picture',
                bytes: bytes,
                filename: _pictureName ?? 'avatar.jpg',
                mimeType: _pictureMime ?? 'image/jpeg',
              ),
      );
      navigator.pop(message);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errors = error.fieldErrors;
        _alert = error.fieldErrors.isEmpty ? error.message : null;
      });
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      if (mounted) setState(() => _alert = friendlyError(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toggle(Set<String> values, String value) => setState(
    () => values.contains(value) ? values.remove(value) : values.add(value),
  );

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data == null) {
      return _loadError == null
          ? const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          : EmptyState(
              title: 'Profil belum bisa dimuat',
              text: _loadError!,
              action: HoloButton(label: 'Coba lagi', onPressed: _load),
            );
    }
    final width = MediaQuery.sizeOf(context).width;
    final sm = width >= 640;
    final lg = width >= 1024;

    final nameField = _textField(
      label: 'Display Name',
      field: 'display_name',
      controller: _name,
      hint: 'Contoh: Fanny',
      maxLength: 15,
      help:
          'Maksimal 15 karakter. Kosongkan jika ingin menampilkan @${data.username}.',
    );
    final phoneField = _textField(
      label: 'Nomor HP',
      field: 'phone_number',
      controller: _phone,
      hint: 'Contoh: 081234567890',
      keyboard: TextInputType.phone,
      required: true,
      help: 'Hanya terlihat olehmu (tidak tampil di profil publik).',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_alert != null) ...[
          _Alert(message: _alert!),
          const SizedBox(height: 20),
        ],
        _SettingsHero(
          children: [
            const _InfoBox(
              title: 'Informasi Profil',
              text:
                  'Foto, nama tampilan, domisili, bio, serta preferensi gaya & '
                  'ukuran membantu pengguna lain mengenalmu. Nomor HP tetap '
                  'tersimpan pribadi.',
            ),
            _FormCard(
              gap: 28,
              children: [
                const _CardTitle(
                  'Informasi profilmu',
                  subtitle: 'Lengkapi profilmu agar proses bertukar pakaian semakin nyaman.',
                ),
                _photoBox(data, sm),
                // .acc-fields: Display Name & Nomor HP berdampingan mulai
                // 640px, Domisili selalu selebar kartu.
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (sm)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: nameField),
                          const SizedBox(width: 20),
                          Expanded(child: phoneField),
                        ],
                      )
                    else ...[
                      nameField,
                      const SizedBox(height: 20),
                      phoneField,
                    ],
                    const SizedBox(height: 20),
                    _domicileField(data),
                  ],
                ),
                _bioField(data),
                Divider(height: 1, color: _Set.pinkLine(0.25)),
                // .acc-prefs-form (jarak 1.5rem)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Preferensi Gaya & Ukuran',
                      style: _text(16, FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kamu bisa memilih lebih dari satu pada setiap kategori.',
                      style: _text(12, FontWeight.w400, AccColors.slate),
                    ),
                    const SizedBox(height: 24),
                    _chipSection(
                      legend: 'Gaya pakaian favorit',
                      field: 'preferred_styles',
                      child: _ChipGrid(
                        columns: lg ? 7 : (sm ? 4 : 2),
                        options: [
                          for (final o in data.styleChoices) (o.value, o.label),
                        ],
                        selected: _styles,
                        onToggle: (v) => _toggle(_styles, v),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _chipSection(
                      legend: 'Ukuran pakaian favorit',
                      field: 'preferred_clothing_sizes',
                      child: _ChipGrid(
                        columns: sm ? 7 : 4,
                        compact: true,
                        options: [
                          for (final o in data.clothingSizeChoices)
                            (o.value, o.label),
                        ],
                        selected: _clothingSizes,
                        onToggle: (v) => _toggle(_clothingSizes, v),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _chipSection(
                      legend: 'Ukuran alas kaki favorit',
                      note: '(standar EU)',
                      field: 'preferred_shoe_sizes',
                      child: _ChipGrid(
                        columns: sm ? 7 : 5,
                        compact: true,
                        options: [
                          for (final o in data.shoeSizeChoices)
                            (o.value, o.label),
                        ],
                        selected: _shoeSizes,
                        onToggle: (v) => _toggle(_shoeSizes, v),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            _FormButtons(saving: _saving, onSave: _save),
          ],
        ),
      ],
    );
  }

  /// Kotak foto profil bergradasi (.acc-photo): avatar + teks di kiri,
  /// tombol upload di kanan (bertumpuk di bawah 640px).
  Widget _photoBox(ProfileEditData data, bool sm) {
    final bytes = _pictureBytes;
    final url = data.profilePicture;
    final Widget image;
    if (bytes != null) {
      image = Image.memory(bytes, fit: BoxFit.cover);
    } else if (url != null) {
      image = WardrobeImage(url: url, semanticLabel: 'Foto profil');
    } else {
      image = Container(
        decoration: const BoxDecoration(gradient: AccGradients.avatar),
        alignment: Alignment.center,
        child: Text(
          data.username.isEmpty ? '?' : data.username[0].toUpperCase(),
          style: _text(20, FontWeight.w700, AccColors.white),
        ),
      );
    }

    final who = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // .acc-photo__avatar: 64px, cincin putih 4px.
        Container(
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AccColors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                offset: const Offset(0, 1),
                blurRadius: 3,
              ),
            ],
          ),
          child: ClipOval(child: image),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Foto Profil', style: _text(14, FontWeight.w700)),
              Text(
                'Format JPG atau PNG, maksimal 5 MB.',
                style: _text(12, FontWeight.w400, AccColors.slate),
              ),
            ],
          ),
        ),
      ],
    );

    final uploadLabel =
        _pictureName ?? (url != null ? 'Ganti foto' : 'Upload fotomu');
    final upload = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [AccColors.berry, Color(0xFFC65A86), AccColors.plum],
        ),
        boxShadow: _Set.softShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: _saving ? null : _pickPicture,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.photo_camera_outlined,
                  size: 16,
                  color: AccColors.white,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    uploadLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _text(12, FontWeight.w700, AccColors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final error = _errors['profile_picture'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _Set.pinkLine(0.35)),
            gradient: LinearGradient(
              colors: [
                AccColors.blush.withValues(alpha: 0.8),
                const Color(0xFFF5E8FA),
                const Color(0xFFEAE6FA),
              ],
            ),
          ),
          child: sm
              ? Row(
                  children: [
                    Expanded(
                      child: Align(alignment: Alignment.centerLeft, child: who),
                    ),
                    const SizedBox(width: 16),
                    Flexible(child: upload),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [who, const SizedBox(height: 16), upload],
                ),
        ),
        if (error != null) _FieldError(error),
      ],
    );
  }

  Widget _textField({
    required String label,
    required String field,
    required TextEditingController controller,
    required String hint,
    required String help,
    int? maxLength,
    TextInputType? keyboard,
    bool required = false,
  }) {
    final error = _errors[field];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label, required: required),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLength: maxLength,
          keyboardType: keyboard,
          style: _text(14, FontWeight.w400),
          decoration: _inputDecoration(hint: hint, hasError: error != null),
        ),
        _Hint(help),
        if (error != null) _FieldError(error),
      ],
    );
  }

  Widget _domicileField(ProfileEditData data) {
    final error = _errors['domicile_code'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _FieldLabel('Domisili', required: true),
        const SizedBox(height: 6),
        LocationInput(
          locations: _locations,
          initialLabel: data.domicile,
          placeholder: 'Ketik kota/kabupaten, mis. Depok',
          loading: _loadingLocations,
          loadError: _locationsError,
          onRetry: _loadLocations,
          hasError: error != null,
          decoration: _inputDecoration(
            hint: 'Ketik kota/kabupaten, mis. Depok',
            hasError: error != null,
          ),
          onChanged: (location) =>
              setState(() => _domicileCode = location?.code ?? ''),
        ),
        const _Hint(
          'Kota/kabupaten tempat tinggal, dipilih dari daftar wilayah Indonesia.',
        ),
        if (error != null) _FieldError(error),
      ],
    );
  }

  Widget _bioField(ProfileEditData data) {
    final error = _errors['bio'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // .acc-bio-head: label di kiri, hitungan karakter di kanan.
        Row(
          children: [
            const Expanded(child: _FieldLabel('Biografi')),
            Text(
              '${_bio.text.length}/${data.bioMax}',
              style: _text(
                11,
                FontWeight.w600,
                AccColors.berry,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _bio,
          minLines: 4,
          maxLines: 6,
          maxLength: data.bioMax,
          style: _text(14, FontWeight.w400),
          decoration: _inputDecoration(
            hint: 'Ceritakan sedikit tentang gaya berpakaianmu...',
            hasError: error != null,
          ),
        ),
        const _Hint('Opsional, maksimal 300 karakter.'),
        if (error != null) _FieldError(error),
      ],
    );
  }

  /// Satu kelompok chip (fieldset + .acc-legend).
  Widget _chipSection({
    required String legend,
    required String field,
    required Widget child,
    String? note,
  }) {
    final error = _errors[field];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: legend,
            children: [
              if (note != null)
                TextSpan(
                  text: ' $note',
                  style: _text(12, FontWeight.w400, AccColors.slate),
                ),
            ],
          ),
          style: _text(12, FontWeight.w700),
        ),
        const SizedBox(height: 8),
        child,
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              error,
              style: _text(12, FontWeight.w600, AccColors.berry),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Keamanan Akun
// ---------------------------------------------------------------------------

class _SecurityForm extends StatefulWidget {
  const _SecurityForm({required this.repo});

  final AccountRepository repo;

  @override
  State<_SecurityForm> createState() => _SecurityFormState();
}

class _SecurityFormState extends State<_SecurityForm> {
  final _old = TextEditingController();
  final _new1 = TextEditingController();
  final _new2 = TextEditingController();
  bool _saving = false;
  bool _deleting = false;
  String? _alert;
  Map<String, String> _errors = const {};

  @override
  void dispose() {
    _old.dispose();
    _new1.dispose();
    _new2.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _alert = null;
      _errors = const {};
    });
    final navigator = Navigator.of(context);
    try {
      final message = await widget.repo.changePassword(
        oldPassword: _old.text,
        newPassword1: _new1.text,
        newPassword2: _new2.text,
      );
      navigator.pop(message);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errors = error.fieldErrors;
        _alert = error.fieldErrors.isEmpty ? error.message : null;
      });
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      if (mounted) setState(() => _alert = friendlyError(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: AccColors.navy.withValues(alpha: 0.4),
      builder: (dialogContext) => const _DeleteAccountDialog(),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    final request = context.read<CookieRequest>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final message = await widget.repo.deleteAccount();
      request.loggedIn = false;
      request.jsonData = {};
      request.cookies = {};
      request.headers.remove('cookie');
      await request.persist('{}');
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginPage()),
        (route) => false,
      );
      showWardrobeToastOn(messenger, message);
    } catch (error) {
      if (mounted) {
        setState(() => _deleting = false);
        showWardrobeToast(context, friendlyError(error));
      }
    }
  }

  /// Input password tanpa label terlihat; teks bantuan di bawahnya diganti
  /// pesan error kalau ada (.acc-field-hint.is-error).
  Widget _password(
    String field,
    TextEditingController controller,
    String hint,
    String help,
  ) {
    final error = _errors[field];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          obscureText: true,
          style: _text(14, FontWeight.w400),
          decoration: _inputDecoration(hint: hint, hasError: error != null),
        ),
        _Hint(error ?? help, isError: error != null),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_alert != null) ...[
          _Alert(message: _alert!),
          const SizedBox(height: 20),
        ],
        _SettingsHero(
          children: [
            const _InfoBox(
              title: 'Informasi Sensitif',
              text:
                  'Semua data pada segmen ini adalah data sensitif. Harap bijak '
                  'dalam mengelolanya.',
            ),
            _FormCard(
              gap: 24,
              children: [
                const _CardTitle('Keamanan akunmu'),
                // .acc-fieldset (jarak 1rem)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _FieldLabel('Ganti Password', required: true),
                    const SizedBox(height: 16),
                    _password(
                      'old_password',
                      _old,
                      'Password lama',
                      'Masukkan password lama kamu saat ini',
                    ),
                    const SizedBox(height: 16),
                    _password(
                      'new_password1',
                      _new1,
                      'Password baru',
                      'Masukkan password baru kamu',
                    ),
                    const SizedBox(height: 16),
                    _password(
                      'new_password2',
                      _new2,
                      'Konfirmasi password baru',
                      'Konfirmasi password baru',
                    ),
                  ],
                ),
                _DangerZone(
                  deleting: _deleting,
                  onDelete: _deleting || _saving ? null : _confirmDelete,
                ),
              ],
            ),
            _FormButtons(saving: _saving, onSave: _save),
          ],
        ),
      ],
    );
  }
}

/// Segmen "Hapus Akun" (.acc-danger): garis pink di atas, kotak ungu muda.
class _DangerZone extends StatelessWidget {
  const _DangerZone({required this.deleting, required this.onDelete});

  final bool deleting;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: _Set.pinkLine())),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AccColors.blush.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AccColors.berry.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Hapus Akun',
              style: _text(12, FontWeight.w800, AccColors.berry),
            ),
            const SizedBox(height: 4),
            Text(
              'Kamu tidak akan bisa memulihkan akunmu lagi setelah dihapus. '
              'Semua aktivitas dalam akunmu akan langsung dihentikan dan kamu '
              'akan langsung logout dari akunmu sekarang.*',
              style: _text(
                12,
                FontWeight.w400,
                AccColors.berry.withValues(alpha: 0.9),
                1.625,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: onDelete,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  backgroundColor: AccColors.berry,
                  foregroundColor: AccColors.white,
                  textStyle: _text(12, FontWeight.w700),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(deleting ? 'Menghapus...' : 'Hapus Akun'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Modal konfirmasi hapus akun (.acc-delete-dialog): judul navy, garis pink,
/// teks berry, tombol Batal hijau & Hapus Akun berry berdampingan.
class _DeleteAccountDialog extends StatelessWidget {
  const _DeleteAccountDialog();

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= 640;
    Widget button(String label, Color color, bool result) => FilledButton(
      onPressed: () => Navigator.of(context).pop(result),
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        backgroundColor: color,
        foregroundColor: AccColors.white,
        textStyle: _text(14, FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(label),
    );

    return Dialog(
      backgroundColor: context.sw.surface(AccColors.white),
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448),
        child: Padding(
          padding: EdgeInsets.all(sm ? 32 : 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Yakin ingin hapus akun?',
                textAlign: TextAlign.center,
                style: _text(sm ? 30 : 24, FontWeight.w800),
              ),
              const SizedBox(height: 16),
              Divider(height: 1, color: _Set.pinkLine()),
              const SizedBox(height: 16),
              Text(
                'Semua akan dihapus dan kamu akan langsung keluar',
                textAlign: TextAlign.center,
                style: _text(sm ? 16 : 14, FontWeight.w500, AccColors.berry),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: button('Batal', _Set.forest, false)),
                  const SizedBox(width: 14),
                  Expanded(child: button('Hapus Akun', AccColors.berry, true)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
