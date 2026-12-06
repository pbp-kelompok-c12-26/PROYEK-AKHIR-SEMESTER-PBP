import 'package:flutter/material.dart';

import '../wardrobe_theme.dart';
import 'holo.dart';
import '../../theme/pink_theme.dart';

/// Kerangka form tambah/edit (di website: modal .wd-modal__panel bergradasi).
/// Header + isi yang bisa di-scroll + footer Batal/Simpan yang selalu terlihat,
/// termasuk saat keyboard muncul.
class WardrobeFormShell extends StatelessWidget {
  const WardrobeFormShell({
    required this.title,
    required this.panels,
    required this.submitLabel,
    required this.onSubmit,
    required this.submitting,
    this.alert,
    this.scrollController,
    this.submitEnabled = true,
    super.key,
  });

  final String title;
  final String? alert;
  final List<Widget> panels;
  final String submitLabel;
  final VoidCallback onSubmit;
  final bool submitting;
  final bool submitEnabled;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 896), // max-w-4xl
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: WdGradients.modal,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  boxShadow: WdShadows.dialog,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: WdText.title.copyWith(
                                fontSize: 20,
                                height: 28 / 20,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Tutup',
                            onPressed: submitting
                                ? null
                                : () => Navigator.of(context).maybePop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: WdColors.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        children: [
                          AnimatedSize(
                            duration: const Duration(milliseconds: 200),
                            child: alert == null
                                ? const SizedBox(width: double.infinity)
                                : Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.sw.surface(WdColors.white),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      alert!,
                                      style: WdText.body.copyWith(
                                        color: WdColors.berry,
                                      ),
                                    ),
                                  ),
                          ),
                          ...panels,
                        ],
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: Row(
                          children: [
                            WdButton.outline(
                              label: 'Batal',
                              onPressed: submitting
                                  ? null
                                  : () => Navigator.of(context).maybePop(),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: HoloButton(
                                  label: submitLabel,
                                  icon: Icons.check_rounded,
                                  loading: submitting,
                                  onPressed: submitEnabled ? onSubmit : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Label + input + pesan error (partials/field.html).
class LabeledField extends StatelessWidget {
  const LabeledField({
    required this.label,
    required this.child,
    this.required = false,
    this.error,
    super.key,
  });

  final String label;
  final bool required;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: label),
              if (required)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: WdColors.berry),
                ),
            ],
          ),
          style: WdText.label,
        ),
        const SizedBox(height: 6),
        child,
        if (error != null && error!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(error!, style: WdText.small.copyWith(color: WdColors.berry)),
        ],
      ],
    );
  }
}

/// Gaya input form (.wd-input / .wd-textarea).
InputDecoration wardrobeInputDecoration({String? hint, bool hasError = false}) {
  final base = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(
      color: hasError ? WdColors.berry : WdColors.navyAlpha(0.15),
    ),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: WdText.body.copyWith(color: WdColors.placeholder),
    isDense: true,
    filled: true,
    // Warna isi dari inputDecorationTheme (putih; tema pink: #FFF0F2).
    counterText: '',
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    border: base,
    enabledBorder: base,
    focusedBorder: base.copyWith(
      borderSide: BorderSide(
        color: hasError ? WdColors.berry : WdColors.plum,
        width: 1.5,
      ),
    ),
  );
}

/// Dropdown form dengan placeholder "Pilih ..." (ClothingItemForm.PLACEHOLDERS).
class FormSelect extends StatelessWidget {
  const FormSelect({
    required this.value,
    required this.options,
    required this.placeholder,
    required this.onChanged,
    this.hasError = false,
    super.key,
  });

  final String value;
  final Map<String, String> options;
  final String placeholder;
  final ValueChanged<String> onChanged;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.only(left: 12, right: 6),
      decoration: BoxDecoration(
        color: context.sw.input(WdColors.white),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasError
              ? WdColors.berry
              : context.sw.border(WdColors.navyAlpha(0.15)),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: options.containsKey(value) ? value : null,
          isExpanded: true,
          hint: Text(
            placeholder,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: WdText.body.copyWith(color: WdColors.navy),
          ),
          borderRadius: BorderRadius.circular(12),
          dropdownColor: context.sw.menu(WdColors.white),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: WdColors.navy,
          ),
          style: WdText.body.copyWith(color: WdColors.navy),
          items: [
            for (final entry in options.entries)
              DropdownMenuItem(
                value: entry.key,
                child: Text(
                  entry.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ),
    );
  }
}

/// Baris field yang jadi beberapa kolom di layar lebar (.wd-form-row--2/--3).
class FormRow extends StatelessWidget {
  const FormRow({required this.children, required this.wide, super.key});

  final List<Widget> children;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            children[i],
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}
