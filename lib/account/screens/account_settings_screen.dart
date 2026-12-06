import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/logic/wardrobe_logic.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/form_parts.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';
import '../../items_for_swap/repositories/items_for_swap_repository.dart';
import '../../onboarding/widgets/onboarding_inputs.dart';
import '../../outfit_calendar/session.dart';
import '../../screens/login.dart';
import '../../widgets/location_input.dart';
import '../account_repository.dart';
import '../../theme/pink_theme.dart';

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
    return Scaffold(
      backgroundColor: context.sw.page(WdColors.cream),
      appBar: AppBar(
        backgroundColor: context.sw.page(WdColors.cream),
        foregroundColor: WdColors.navy,
        scrolledUnderElevation: 0,
        title: const Text('Pengaturan Akun'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(
            'PENGATURAN AKUN',
            style: WdText.eyebrow.copyWith(color: WdColors.plum),
          ),
          const SizedBox(height: 4),
          const Text('Edit Profil Kamu', style: WdText.pageTitle),
          const SizedBox(height: 16),
          Row(
            children: [
              _TabButton(
                label: 'Informasi Profil',
                active: _tab == AccountSettingsTab.profile,
                onTap: () => setState(() => _tab = AccountSettingsTab.profile),
              ),
              const SizedBox(width: 8),
              _TabButton(
                label: 'Keamanan Akun',
                active: _tab == AccountSettingsTab.security,
                onTap: () => setState(() => _tab = AccountSettingsTab.security),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_tab == AccountSettingsTab.profile)
            _ProfileForm(repo: _repo)
          else
            _SecurityForm(repo: _repo),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? WdColors.navy : WdColors.white,
      shape: StadiumBorder(
        side: BorderSide(color: WdColors.navyAlpha(active ? 1 : 0.12)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: active ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: WdText.small.copyWith(
              fontWeight: FontWeight.w700,
              color: active ? WdColors.white : WdColors.navy,
            ),
          ),
        ),
      ),
    );
  }
}

/// Banner info gradasi (.acc-settings-info).
class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // Tema pink: kotak info polos #FCE9ED (theme-pink.css).
        gradient: context.sw.isPink ? null : WdGradients.info,
        color: context.sw.isPink ? PinkColors.info : null,
        borderRadius: BorderRadius.circular(20),
        border: context.sw.isPink
            ? Border.all(color: PinkColors.infoBorder)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: WdText.title),
          const SizedBox(height: 6),
          Text(text, style: WdText.body),
        ],
      ),
    );
  }
}

/// Kotak error di atas form (.acc-alert).
class _Alert extends StatelessWidget {
  const _Alert({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Text(
        message,
        style: WdText.small.copyWith(color: const Color(0xFFB91C1C)),
      ),
    );
  }
}

class _FormButtons extends StatelessWidget {
  const _FormButtons({required this.saving, required this.onSave});

  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton(
          onPressed: saving ? null : () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            foregroundColor: WdColors.navy,
            minimumSize: const Size(0, 44),
            shape: const StadiumBorder(),
          ),
          child: const Text('Batal'),
        ),
        const SizedBox(width: 8),
        HoloButton(
          label: 'Simpan perubahan',
          height: 44,
          loading: saving,
          onPressed: saving ? null : onSave,
        ),
      ],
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
    final wide = MediaQuery.sizeOf(context).width >= WdBreakpoints.md;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _InfoBanner(
          title: 'Informasi Profil',
          text:
              'Foto, nama tampilan, domisili, bio, serta preferensi gaya & ukuran '
              'membantu pengguna lain mengenalmu. Nomor HP tetap tersimpan pribadi.',
        ),
        if (_alert != null) ...[
          const SizedBox(height: 16),
          _Alert(message: _alert!),
        ],
        const SizedBox(height: 16),
        WdPanel(
          title: 'Informasi profilmu',
          children: [
            const Text(
              'Lengkapi profilmu agar proses bertukar pakaian semakin nyaman.',
              style: WdText.small,
            ),
            const SizedBox(height: 16),
            _avatarRow(data),
            const SizedBox(height: 16),
            FormRow(
              wide: wide,
              children: [
                LabeledField(
                  label: 'Display Name',
                  error: _errors['display_name'],
                  child: _field(
                    _name,
                    hint: 'Contoh: Fanny',
                    maxLength: 15,
                    help:
                        'Maksimal 15 karakter. Kosongkan jika ingin menampilkan @${data.username}.',
                    hasError: _errors.containsKey('display_name'),
                  ),
                ),
                LabeledField(
                  label: 'Nomor HP',
                  required: true,
                  error: _errors['phone_number'],
                  child: _field(
                    _phone,
                    hint: 'Contoh: 081234567890',
                    keyboard: TextInputType.phone,
                    help: 'Hanya terlihat olehmu (tidak tampil di profil publik).',
                    hasError: _errors.containsKey('phone_number'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Domisili',
              required: true,
              error: _errors['domicile_code'],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LocationInput(
                    locations: _locations,
                    initialLabel: data.domicile,
                    placeholder: 'Ketik kota/kabupaten, mis. Depok',
                    loading: _loadingLocations,
                    loadError: _locationsError,
                    onRetry: _loadLocations,
                    hasError: _errors.containsKey('domicile_code'),
                    onChanged: (location) =>
                        setState(() => _domicileCode = location?.code ?? ''),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Kota/kabupaten tempat tinggal, dipilih dari daftar wilayah Indonesia.',
                    style: WdText.tiny,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Biografi',
              error: _errors['bio'],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _bio,
                    minLines: 3,
                    maxLines: 5,
                    maxLength: data.bioMax,
                    buildCounter: (
                      _, {
                      required currentLength,
                      required isFocused,
                      maxLength,
                    }) => null,
                    style: WdText.body.copyWith(color: WdColors.navy),
                    decoration: wardrobeInputDecoration(
                      hint: 'Ceritakan sedikit tentang gaya berpakaianmu...',
                      hasError: _errors.containsKey('bio'),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Opsional, maksimal 300 karakter.',
                          style: WdText.tiny,
                        ),
                      ),
                      Text(
                        '${_bio.text.length}/${data.bioMax}',
                        style: WdText.tiny,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        WdPanel(
          title: 'Preferensi Gaya & Ukuran',
          children: [
            const Text(
              'Kamu bisa memilih lebih dari satu pada setiap kategori.',
              style: WdText.small,
            ),
            const SizedBox(height: 16),
            const Text('Gaya pakaian favorit', style: WdText.label),
            const SizedBox(height: 8),
            OnbChipGrid<String>(
              columns: wide ? 4 : 2,
              options: [for (final o in data.styleChoices) (o.value, o.label)],
              selected: _styles,
              onToggle: (v) => _toggle(_styles, v),
            ),
            const SizedBox(height: 16),
            const Text('Ukuran pakaian favorit', style: WdText.label),
            const SizedBox(height: 8),
            OnbChipGrid<String>(
              columns: wide ? 7 : 4,
              tall: true,
              options: [
                for (final o in data.clothingSizeChoices) (o.value, o.label),
              ],
              selected: _clothingSizes,
              onToggle: (v) => _toggle(_clothingSizes, v),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ukuran alas kaki favorit (standar EU)',
              style: WdText.label,
            ),
            const SizedBox(height: 8),
            OnbChipGrid<String>(
              columns: wide ? 7 : 5,
              tall: true,
              options: [
                for (final o in data.shoeSizeChoices) (o.value, o.label),
              ],
              selected: _shoeSizes,
              onToggle: (v) => _toggle(_shoeSizes, v),
            ),
            if (_errors['preferred_shoe_sizes'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _errors['preferred_shoe_sizes']!,
                  style: WdText.small.copyWith(color: WdColors.berry),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _FormButtons(saving: _saving, onSave: _save),
      ],
    );
  }

  Widget _avatarRow(ProfileEditData data) {
    final bytes = _pictureBytes;
    final url = data.profilePicture;
    final Widget image;
    if (bytes != null) {
      image = Image.memory(bytes, fit: BoxFit.cover);
    } else if (url != null) {
      image = WardrobeImage(url: url, semanticLabel: 'Foto profil');
    } else {
      image = Container(
        decoration: const BoxDecoration(gradient: WdGradients.chip),
        alignment: Alignment.center,
        child: Text(
          data.username.isEmpty ? '?' : data.username[0].toUpperCase(),
          style: WdText.pageTitle.copyWith(color: WdColors.white),
        ),
      );
    }
    return Row(
      children: [
        ClipOval(child: SizedBox(width: 72, height: 72, child: image)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Foto Profil', style: WdText.label),
              const SizedBox(height: 2),
              Text(
                _pictureName ?? 'Format JPG atau PNG, maksimal 5 MB.',
                style: WdText.tiny,
              ),
              if (_errors['profile_picture'] != null)
                Text(
                  _errors['profile_picture']!,
                  style: WdText.tiny.copyWith(color: WdColors.berry),
                ),
              const SizedBox(height: 6),
              OutlinedButton(
                onPressed: _saving ? null : _pickPicture,
                style: OutlinedButton.styleFrom(
                  foregroundColor: WdColors.navy,
                  shape: const StadiumBorder(),
                ),
                child: const Text('Pilih foto'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller, {
    String? hint,
    String? help,
    int? maxLength,
    TextInputType? keyboard,
    bool hasError = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          maxLength: maxLength,
          keyboardType: keyboard,
          buildCounter: (
            _, {
            required currentLength,
            required isFocused,
            maxLength,
          }) => null,
          style: WdText.body.copyWith(color: WdColors.navy),
          decoration: wardrobeInputDecoration(hint: hint, hasError: hasError),
        ),
        if (help != null) ...[
          const SizedBox(height: 4),
          Text(help, style: WdText.tiny),
        ],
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
      builder: (dialogContext) => AlertDialog(
        backgroundColor: context.sw.surface(WdColors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Yakin ingin hapus akun?',
          textAlign: TextAlign.center,
          style: WdText.title,
        ),
        content: const Text(
          'Semua akan dihapus dan kamu akan langsung keluar',
          textAlign: TextAlign.center,
          style: WdText.body,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: OutlinedButton.styleFrom(
              foregroundColor: WdColors.navy,
              shape: const StadiumBorder(),
            ),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              shape: const StadiumBorder(),
            ),
            child: const Text('Hapus Akun'),
          ),
        ],
      ),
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

  @override
  Widget build(BuildContext context) {
    Widget password(
      String label,
      String field,
      TextEditingController controller,
      String hint,
      String help,
    ) {
      final error = _errors[field];
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: LabeledField(
          label: label,
          error: error,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: controller,
                obscureText: true,
                style: WdText.body.copyWith(color: WdColors.navy),
                decoration: wardrobeInputDecoration(
                  hint: hint,
                  hasError: error != null,
                ),
              ),
              if (error == null) ...[
                const SizedBox(height: 4),
                Text(help, style: WdText.tiny),
              ],
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _InfoBanner(
          title: 'Informasi Sensitif',
          text: 'Semua data pada segmen ini adalah data sensitif. Harap bijak dalam mengelolanya.',
        ),
        if (_alert != null) ...[
          const SizedBox(height: 16),
          _Alert(message: _alert!),
        ],
        const SizedBox(height: 16),
        WdPanel(
          title: 'Keamanan akunmu',
          children: [
            Text.rich(
              TextSpan(
                text: 'Ganti Password ',
                style: WdText.label,
                children: [
                  TextSpan(
                    text: '*',
                    style: WdText.label.copyWith(
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            password(
              'Password lama',
              'old_password',
              _old,
              'Password lama',
              'Masukkan password lama kamu saat ini',
            ),
            password(
              'Password baru',
              'new_password1',
              _new1,
              'Password baru',
              'Masukkan password baru kamu',
            ),
            password(
              'Konfirmasi password baru',
              'new_password2',
              _new2,
              'Konfirmasi password baru',
              'Konfirmasi password baru',
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hapus Akun',
                    style: WdText.label.copyWith(
                      color: const Color(0xFFB91C1C),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Kamu tidak akan bisa memulihkan akunmu lagi setelah dihapus. '
                    'Semua aktivitas dalam akunmu akan langsung dihentikan dan kamu '
                    'akan langsung logout dari akunmu sekarang.*',
                    style: WdText.small,
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: _deleting || _saving ? null : _confirmDelete,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(_deleting ? 'Menghapus...' : 'Hapus Akun'),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _FormButtons(saving: _saving, onSave: _save),
      ],
    );
  }
}
