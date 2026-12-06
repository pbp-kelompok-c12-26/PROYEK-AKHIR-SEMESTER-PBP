import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../onboarding_data.dart';
import '../onboarding_style.dart';
import 'onboarding_inputs.dart';
import 'onboarding_layout.dart';
import 'welcome_art.dart';

// Tampilan ketiga langkah onboarding. Semua data & aksi datang dari OnboardingScreen.

/// Langkah 1: Welcome (templates/home/onboarding.html).
class WelcomeStep extends StatelessWidget {
  const WelcomeStep({required this.onStart, super.key});

  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final sm = Onb.isSm(context);
    final lg = Onb.isLg(context);
    final copy = _WelcomeCopy(onStart: onStart);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1152),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sm ? 32 : 20,
            vertical: lg ? 48 : 32,
          ),
          // .home-welcome: 1 kolom di HP, 2 kolom (1.1fr 1fr) mulai lg
          child: lg
              ? Row(
                  children: [
                    const Expanded(flex: 11, child: WelcomeArt()),
                    const SizedBox(width: 56),
                    Expanded(flex: 10, child: copy),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const WelcomeArt(),
                    const SizedBox(height: 32),
                    copy,
                  ],
                ),
        ),
      ),
    );
  }
}

class _WelcomeCopy extends StatelessWidget {
  const _WelcomeCopy({required this.onStart});

  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final sm = Onb.isSm(context);
    final lg = Onb.isLg(context);
    final align = lg ? TextAlign.left : TextAlign.center;
    final titleSize = lg ? 48.0 : (sm ? 36.0 : 30.0);

    return Column(
      crossAxisAlignment: lg
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text('SELAMAT DATANG', style: Onb.eyebrow(context), textAlign: align),
        const SizedBox(height: 8),
        OnbTitle(
          title: 'Hai, selamat datang di',
          highlight: 'Swapdrobe',
          textAlign: align,
          style: Onb.text(
            titleSize,
            weight: FontWeight.w800,
            height: lg ? 1 : (sm ? 40 / 36 : 1.1),
            letterSpacing: titleSize * -0.025,
          ),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 576),
          child: Text(
            'Lemari digital, mix & match outfit, dan tukar pakaian pre-loved. '
            'Semua dalam satu tempat.',
            textAlign: align,
            style: Onb.text(
              sm ? 18 : 16,
              color: WdColors.slate,
              height: sm ? 28 / 18 : 1.625,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: lg ? WrapAlignment.start : WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final point in OnboardingChoices.welcomePoints)
              _WelcomePoint(point),
          ],
        ),
        const SizedBox(height: 32),
        const OnbProgress(step: 1),
        const SizedBox(height: 24),
        OnbHoloButton(
          label: 'Mulai',
          onPressed: onStart,
          height: 56,
          fontSize: 16,
          gap: 12,
          horizontalPadding: 32,
          trailing: const OnbIcon(
            OnbIcon.arrowRight,
            size: 20,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

/// .home-welcome__point
class _WelcomePoint extends StatelessWidget {
  const _WelcomePoint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return OnbFrostedPill(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      background: Onb.white(0.8),
      border: Onb.navy(0.1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: Onb.berryGradient,
            ),
          ),
          const SizedBox(width: 6),
          // Flexible: di layar yang sangat sempit teks dipotong, tidak overflow.
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Onb.text(12, weight: FontWeight.w600, height: 16 / 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kerangka langkah 2 & 3 (.home-onb-step): judul, kartu form, tombol Kembali/Lanjut.
class _StepFrame extends StatelessWidget {
  const _StepFrame({
    required this.heading,
    required this.card,
    required this.nav,
  });

  final Widget heading;
  final Widget card;
  final Widget nav;

  @override
  Widget build(BuildContext context) {
    final sm = Onb.isSm(context);
    final lg = Onb.isLg(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 768),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sm ? 32 : 20,
            vertical: lg ? 40 : 32,
          ),
          child: Column(
            children: [
              heading,
              const SizedBox(height: 32), // .home-onb-form { margin-top: 2rem }
              card,
              const SizedBox(
                height: 24,
              ), // .home-onb-nav { margin-top: 1.5rem }
              SizedBox(width: double.infinity, child: nav),
            ],
          ),
        ),
      ),
    );
  }
}

/// Langkah 2: Set Up Profil (templates/home/onboarding_profile.html).
class ProfileStep extends StatelessWidget {
  const ProfileStep({
    required this.nameController,
    required this.bioController,
    required this.styles,
    required this.onToggleStyle,
    required this.initial,
    required this.savedPictureUrl,
    required this.pickedPicture,
    required this.pickedPictureName,
    required this.onPickPicture,
    required this.errors,
    required this.onBack,
    required this.onNext,
    required this.busy,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController bioController;
  final Set<String> styles;
  final ValueChanged<String> onToggleStyle;
  final String initial;
  final String? savedPictureUrl;
  final Uint8List? pickedPicture;
  final String? pickedPictureName;
  final VoidCallback? onPickPicture;
  final Map<String, String> errors;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final columns = Onb.isLg(context) ? 7 : (Onb.isSm(context) ? 4 : 2);
    return _StepFrame(
      heading: const OnbHeading(
        eyebrow: 'LANGKAH 1 DARI 2',
        title: 'Set Up',
        highlight: 'Profil Kamu',
        subtitle: 'Ini membantu orang lain mengenalmu saat bertukar pakaian.',
      ),
      card: OnbCard(
        spacing: 28,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OnbFieldHeader(
                label: 'Display name',
                hint: 'Nama yang dilihat orang lain, maksimal 15 karakter.',
              ),
              OnbTextField(
                controller: nameController,
                placeholder: 'Contoh: Fanny',
                maxLength: 15,
              ),
              OnbError(errors['display_name']),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OnbFieldHeader(label: 'Foto profil'),
              const SizedBox(height: 8),
              _PhotoPicker(
                initial: initial,
                savedUrl: savedPictureUrl,
                pickedBytes: pickedPicture,
                pickedName: pickedPictureName,
                onPick: onPickPicture,
              ),
              OnbError(errors['profile_picture']),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OnbFieldHeader(
                label: 'Biografi',
                hint: 'Opsional, maksimal 300 karakter.',
              ),
              OnbTextField(
                controller: bioController,
                placeholder: 'Ceritakan sedikit tentang gaya berpakaianmu...',
                multiline: true,
              ),
              OnbError(errors['bio']),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OnbFieldHeader(
                label: 'Style favorit',
                hint: 'Kamu bisa pilih lebih dari satu.',
                chips: true,
              ),
              OnbChipGrid<String>(
                options: OnboardingChoices.styles,
                selected: styles,
                onToggle: onToggleStyle,
                columns: columns,
              ),
              OnbError(errors['preferred_styles']),
            ],
          ),
        ],
      ),
      // Wrap (bukan Row): di layar sangat sempit tombol turun ke baris baru.
      nav: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          OnbBackButton(onPressed: onBack),
          OnbHoloButton(
            label: 'Lanjut',
            onPressed: onNext,
            loading: busy,
            trailing: const OnbIcon(OnbIcon.arrowRight, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// .home-onb-photo: avatar bulat + kotak "Upload fotomu".
class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.initial,
    required this.savedUrl,
    required this.pickedBytes,
    required this.pickedName,
    required this.onPick,
  });

  final String initial;
  final String? savedUrl;
  final Uint8List? pickedBytes;
  final String? pickedName;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    // Sama dengan script di onboarding_profile.html: setelah memilih file,
    // pratinjau tampil dan judul berganti jadi nama file.
    final title =
        pickedName ?? (savedUrl != null ? 'Ganti foto' : 'Upload fotomu');
    final initialText = Text(
      initial,
      style: Onb.text(
        20,
        weight: FontWeight.w700,
        color: Colors.white,
        height: 28 / 20,
      ),
    );

    Widget avatarContent = initialText;
    if (pickedBytes != null) {
      avatarContent = Image.memory(
        pickedBytes!,
        fit: BoxFit.cover,
        width: 64,
        height: 64,
      );
    } else if (savedUrl != null) {
      avatarContent = Image.network(
        savedUrl!,
        fit: BoxFit.cover,
        width: 64,
        height: 64,
        errorBuilder: (_, _, _) => initialText,
      );
    }

    final upload = Material(
      color: const Color(0xFFDCEBFF),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(16),
        // :hover -> #CFE2FF
        highlightColor: const Color(0xFFCFE2FF),
        splashFactory: NoSplash.splashFactory,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const OnbIcon(
                OnbIcon.camera,
                size: 24,
                stroke: 1.8,
                color: WdColors.navy,
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Onb.text(
                        14,
                        weight: FontWeight.w700,
                        height: 20 / 14,
                      ),
                    ),
                    Text(
                      'JPG atau PNG, maks. 5 MB',
                      style: Onb.text(11, color: WdColors.slate),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: Onb.berryGradient,
            boxShadow: [
              const BoxShadow(color: Colors.white, spreadRadius: 4),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                offset: const Offset(0, 1),
                blurRadius: 3,
                spreadRadius: 4,
              ),
            ],
          ),
          child: ClipOval(child: Center(child: avatarContent)),
        ),
        const SizedBox(width: 16),
        // flex: 1 di HP, lebar sesuai isi mulai sm
        if (Onb.isSm(context))
          Flexible(child: upload)
        else
          Expanded(child: upload),
      ],
    );
  }
}

/// Langkah 3: Preferensi Ukuran (templates/home/onboarding_sizes.html).
class SizesStep extends StatelessWidget {
  const SizesStep({
    required this.clothingSizes,
    required this.shoeSizes,
    required this.onToggleClothing,
    required this.onToggleShoe,
    required this.errors,
    required this.onBack,
    required this.onFinish,
    required this.busy,
    super.key,
  });

  final Set<String> clothingSizes;
  final Set<int> shoeSizes;
  final ValueChanged<String> onToggleClothing;
  final ValueChanged<int> onToggleShoe;
  final Map<String, String> errors;
  final VoidCallback? onBack;
  final VoidCallback? onFinish;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final sm = Onb.isSm(context);
    return _StepFrame(
      heading: const OnbHeading(
        eyebrow: 'LANGKAH 2 DARI 2',
        title: 'Tentukan',
        highlight: 'Preferensi Ukuranmu',
        subtitle: 'Ini membantu kami merekomendasikan pakaian dengan ukuran yang pas buat kamu.',
      ),
      card: OnbCard(
        spacing: 32,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OnbFieldHeader(
                label: 'Ukuran pakaian',
                hint: 'Kamu bisa pilih lebih dari satu sesuai preferensi ukuranmu.',
                chips: true,
              ),
              OnbChipGrid<String>(
                options: [
                  for (final size in OnboardingChoices.clothingSizes)
                    (size, size),
                ],
                selected: clothingSizes,
                onToggle: onToggleClothing,
                columns: sm ? 7 : 4,
                tall: true,
              ),
              OnbError(errors['preferred_clothing_sizes']),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OnbFieldHeader(
                label: 'Ukuran sepatu',
                note: '(standar EU)',
                hint: 'Kamu bisa pilih lebih dari satu.',
                chips: true,
              ),
              OnbChipGrid<int>(
                options: [
                  for (final size in OnboardingChoices.shoeSizes)
                    (size, '$size'),
                ],
                selected: shoeSizes,
                onToggle: onToggleShoe,
                columns: sm ? 7 : 5,
                tall: true,
              ),
              OnbError(errors['preferred_shoe_sizes']),
            ],
          ),
        ],
      ),
      // Wrap (bukan Row): di layar sangat sempit tombol turun ke baris baru.
      nav: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          OnbBackButton(onPressed: onBack),
          OnbHoloButton(
            label: 'Selesai',
            onPressed: onFinish,
            loading: busy,
            leading: const OnbIcon(OnbIcon.check, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
