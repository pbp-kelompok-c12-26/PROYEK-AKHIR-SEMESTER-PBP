import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../digital_wardrobe/data/wardrobe_api.dart';
import '../digital_wardrobe/logic/wardrobe_logic.dart' show imageMimeFor;
import '../digital_wardrobe/widgets/common.dart';
import '../digital_wardrobe/widgets/holo.dart';
import '../main.dart';
import '../outfit_calendar/session.dart';
import 'onboarding_data.dart';
import 'onboarding_repository.dart';
import 'onboarding_style.dart';
import 'widgets/onboarding_layout.dart';
import 'widgets/onboarding_steps.dart';

/// Onboarding di login pertama (home/views.py: onboarding):
/// 1) Welcome, 2) Set Up Profil, 3) Preferensi Ukuran.
///
/// Sama dengan website:
/// - Setiap pindah langkah, form diisi ulang dari data yang tersimpan di server
///   (di website setiap langkah adalah halaman baru), jadi isian yang belum
///   dikirim hilang saat menekan "Kembali".
/// - "Lanjut" menyimpan profil, "Selesai" menyimpan ukuran, "Lewati" langsung selesai.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({this.repository, super.key});

  /// Diisi saat test; normalnya dibuat dari CookieRequest.
  final OnboardingRepository? repository;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final OnboardingRepository _repository =
      widget.repository ??
      OnboardingRepository(WardrobeApi(context.read<CookieRequest>()));

  int _step = 1;
  bool _busy = false;

  /// Profil terakhir yang tersimpan di server (null = belum dimuat).
  OnboardingProfile? _saved;
  Object? _loadError;

  // Isian langkah 2
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final Set<String> _styles = {};
  Uint8List? _pictureBytes;
  String? _pictureName;
  String? _pictureMime;

  // Isian langkah 3
  final Set<String> _clothingSizes = {};
  final Set<int> _shoeSizes = {};

  /// Error per field dari server, mis. {'display_name': 'This field is required.'}.
  Map<String, String> _errors = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final profile = await _repository.fetch();
      if (!mounted) return;
      setState(() {
        _saved = profile;
        _fillForms();
      });
    } catch (error) {
      if (!mounted) return;
      if (error is SessionExpiredException) {
        await goToLoginAfterSessionExpired(context);
        return;
      }
      setState(() => _loadError = error);
    }
  }

  /// Isi form dari data tersimpan, seperti halaman website yang baru dibuka.
  void _fillForms() {
    final saved = _saved;
    if (saved == null) return;
    _nameController.text = saved.displayName;
    _bioController.text = saved.bio;
    _styles
      ..clear()
      ..addAll(saved.styles);
    _clothingSizes
      ..clear()
      ..addAll(saved.clothingSizes);
    _shoeSizes
      ..clear()
      ..addAll(saved.shoeSizes);
    _pictureBytes = null;
    _pictureName = null;
    _pictureMime = null;
    _errors = {};
  }

  void _goToStep(int step) {
    setState(() {
      _step = step;
      _fillForms();
    });
  }

  void _toggle<T>(Set<T> values, T value) {
    setState(
      () => values.contains(value) ? values.remove(value) : values.add(value),
    );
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
        // Format & ukuran dicek server (validate_profile_picture), sama seperti website.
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

  /// Jalankan aksi ke server: error field tampil di bawah input, error lain jadi toast.
  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _errors = {};
    });
    try {
      await action();
    } catch (error) {
      if (!mounted) return;
      if (error is SessionExpiredException) {
        await goToLoginAfterSessionExpired(context);
        return;
      }
      if (error is ApiException && error.fieldErrors.isNotEmpty) {
        setState(() => _errors = error.fieldErrors);
      } else {
        showWardrobeToast(context, friendlyError(error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitProfile() => _run(() async {
    final saved = await _repository.saveProfile(
      displayName: _nameController.text,
      bio: _bioController.text,
      styles: [
        for (final (value, _) in OnboardingChoices.styles)
          if (_styles.contains(value)) value,
      ],
      picture: _pictureBytes == null
          ? null
          : UploadFile(
              field: 'profile_picture',
              bytes: _pictureBytes!,
              filename: _pictureName ?? 'foto.jpg',
              mimeType: _pictureMime!,
            ),
    );
    if (!mounted) return;
    _saved = saved;
    _goToStep(3);
  });

  Future<void> _submitSizes() => _run(() async {
    final message = await _repository.saveSizes(
      clothingSizes: [
        for (final size in OnboardingChoices.clothingSizes)
          if (_clothingSizes.contains(size)) size,
      ],
      shoeSizes: [
        for (final size in OnboardingChoices.shoeSizes)
          if (_shoeSizes.contains(size)) size,
      ],
    );
    if (mounted) _openHome(message);
  });

  Future<void> _skip() => _run(() async {
    await _repository.skip();
    if (mounted) _openHome(null);
  });

  /// Masuk ke aplikasi (redirect ke home:index di website).
  void _openHome(String? message) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const AppShell()),
      (route) => false,
    );
    if (message == null || message.isEmpty) return;
    // .home-message: kotak navy dengan teks putih tebal
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF171F63),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Text(
            message,
            style: Onb.text(
              14,
              weight: FontWeight.w600,
              color: Colors.white,
              height: 20 / 14,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Tombol back HP: mundur satu langkah, seperti tombol back browser.
      canPop: _step == 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _goToStep(_step - 1);
      },
      child: Scaffold(
        body: OnbBackground(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, viewport) => SingleChildScrollView(
                // min-height: 100vh
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: viewport.maxHeight),
                  child: Column(
                    // Welcome berada di tengah sisa layar (.home-welcome { flex: 1; align-items: center }),
                    // langkah 2 & 3 mulai dari atas.
                    mainAxisAlignment: _step == 1
                        ? MainAxisAlignment.spaceBetween
                        : MainAxisAlignment.start,
                    children: [
                      OnbHeader(
                        step: _step == 1 ? null : _step,
                        onSkip: _busy ? null : _skip,
                      ),
                      _buildStep(),
                      if (_step == 1) const SizedBox.shrink(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep() {
    if (_step == 1) {
      return WelcomeStep(onStart: _busy ? null : () => _goToStep(2));
    }
    final saved = _saved;
    if (saved == null) {
      if (_loadError == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return Center(
        child: EmptyState(
          title: 'Profil belum bisa dimuat',
          text: friendlyError(_loadError),
          action: HoloButton(
            label: 'Coba lagi',
            icon: Icons.refresh_rounded,
            onPressed: _load,
          ),
        ),
      );
    }
    if (_step == 2) {
      return ProfileStep(
        nameController: _nameController,
        bioController: _bioController,
        styles: _styles,
        onToggleStyle: (value) => _toggle(_styles, value),
        initial: saved.initial,
        savedPictureUrl: saved.pictureUrl,
        pickedPicture: _pictureBytes,
        pickedPictureName: _pictureName,
        onPickPicture: _busy ? null : _pickPicture,
        errors: _errors,
        onBack: _busy ? null : () => _goToStep(1),
        onNext: _busy ? null : _submitProfile,
        busy: _busy,
      );
    }
    return SizesStep(
      clothingSizes: _clothingSizes,
      shoeSizes: _shoeSizes,
      onToggleClothing: (value) => _toggle(_clothingSizes, value),
      onToggleShoe: (value) => _toggle(_shoeSizes, value),
      errors: _errors,
      onBack: _busy ? null : () => _goToStep(2),
      onFinish: _busy ? null : _submitSizes,
      busy: _busy,
    );
  }
}
