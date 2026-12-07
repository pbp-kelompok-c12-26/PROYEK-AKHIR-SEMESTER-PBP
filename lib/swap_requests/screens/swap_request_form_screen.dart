import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/form_parts.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';
import '../data/swap_request_repository.dart';
import '../models/swap_request.dart';
import '../swap_request_routes.dart';
import '../widgets/swap_parts.dart';
import 'swap_request_detail_screen.dart';
import 'swap_request_sent_screen.dart';
import '../../theme/pink_theme.dart';

/// Form "Tambahkan pakaian untuk ditukar" / "Edit swap request kamu"
/// (templates/swap_requests/form.html, gaya .sw-fmodal).
class SwapRequestFormScreen extends StatefulWidget {
  const SwapRequestFormScreen.create({
    required int this.requestedItemId,
    this.repository,
    super.key,
  }) : swapId = null;

  const SwapRequestFormScreen.edit({
    required int this.swapId,
    this.repository,
    super.key,
  }) : requestedItemId = null;

  /// ID pakaian yang diminta (mode ajukan baru).
  final int? requestedItemId;

  /// ID request yang diedit (mode edit).
  final int? swapId;
  final SwapRequestRepository? repository;

  bool get isEdit => swapId != null;

  @override
  State<SwapRequestFormScreen> createState() => _SwapRequestFormScreenState();
}

class _SwapRequestFormScreenState extends State<SwapRequestFormScreen> {
  late final SwapRequestRepository _repository =
      widget.repository ?? swapRepositoryOf(context);
  final _message = TextEditingController();

  SwapFormContext? _form;
  int? _offeredId;
  bool _saving = false;
  String? _alert;
  String? _offerError;
  String? _messageError;

  String get _title => widget.isEdit
      ? 'Edit swap request kamu'
      : 'Tambahkan pakaian untuk ditukar';

  String get _submitLabel =>
      widget.isEdit ? 'Simpan perubahan' : 'Tambahkan request';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final form = widget.isEdit
          ? await _repository.fetchEditContext(widget.swapId!)
          : await _repository.fetchCreateContext(widget.requestedItemId!);
      if (!mounted) return;
      if (form.existingRequestId != null) {
        _openExisting(form);
        return;
      }
      setState(() {
        _form = form;
        _offeredId = form.offeredItemId;
        _message.text = form.message;
      });
    } catch (error) {
      if (!mounted) return;
      if (error is SessionExpiredException) {
        await handleSwapError(context, error);
        return;
      }
      // Sama dengan redirect website: kembali + pesan error.
      showWardrobeToastOn(messenger, swapErrorMessage(error));
      navigator.pop(false);
    }
  }

  /// Sudah ada request aktif untuk pakaian ini: buka detailnya (views.create).
  void _openExisting(SwapFormContext form) {
    showWardrobeToast(context, form.existingMessage);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => WardrobeTheme(
          child: SwapRequestDetailScreen(swapId: form.existingRequestId!),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final form = _form;
    if (form == null || _saving) return;
    setState(() {
      _alert = null;
      _offerError = _offeredId == null ? 'This field is required.' : null;
      _messageError = null;
    });
    if (_offeredId == null) return;
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      if (widget.isEdit) {
        await _repository.update(
          widget.swapId!,
          offeredItemId: _offeredId!,
          message: _message.text,
        );
        showWardrobeToastOn(messenger, 'Swap request diperbarui.');
        navigator.pop(true);
        return;
      }
      // Pemeriksaan ulang saat kirim agar request aktif tidak terduplikasi.
      final latest = await _repository.fetchCreateContext(
        widget.requestedItemId!,
      );
      if (!mounted) return;
      if (latest.existingRequestId != null) {
        _openExisting(latest);
        return;
      }
      final swap = await _repository.create(
        requestedItemId: widget.requestedItemId!,
        offeredItemId: _offeredId!,
        message: _message.text,
      );
      if (!mounted) return;
      refreshSwapBadge(context);
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              WardrobeTheme(child: SwapRequestSentScreen(swap: swap)),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _offerError = error.fieldErrors['offered_item_id'];
        _messageError = error.fieldErrors['message'];
        final requested = error.fieldErrors['requested_item_id'];
        _alert =
            requested ??
            (_offerError == null && _messageError == null
                ? error.message
                : null);
      });
    } catch (error) {
      if (mounted) await handleSwapError(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = _form;
    return Scaffold(
      backgroundColor: context.sw.page(WdColors.cream),
      body: SafeArea(
        child: form == null
            ? const Center(child: _LoadingPill())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [_panel(form)],
              ),
      ),
    );
  }

  Widget _panel(SwapFormContext form) {
    SwapItem? offered;
    for (final item in form.offerableItems) {
      if (item.id == _offeredId) offered = item;
    }
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: WdGradients.modal,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: WdColors.navyAlpha(0.35),
            offset: const Offset(0, 18),
            blurRadius: 40,
            spreadRadius: -20,
          ),
        ],
      ),
      child: Stack(
        children: [
          // .sw-fmodal__glow
          Positioned(
            right: -64,
            top: -80,
            child: IgnorePointer(
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                child: Container(
                  width: 256,
                  height: 256,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _title,
                          style: WdText.title.copyWith(
                            fontSize: 20,
                            height: 28 / 20,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.of(context).pop(false),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: WdColors.navy,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_alert != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: context.sw.surface(WdColors.white),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _alert!,
                      style: WdText.body.copyWith(color: WdColors.berry),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                _itemsPanel(form, offered),
                const SizedBox(height: 16),
                _infoPanel(form),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      WdButton.outline(
                        label: 'Batal',
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: HoloButton(
                          label: _submitLabel,
                          icon: Icons.check_rounded,
                          loading: _saving,
                          onPressed: _saving ? null : _submit,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Panel kiri: pratinjau pakaian ditawarkan ⇅ pakaian yang didapat.
  Widget _itemsPanel(SwapFormContext form, SwapItem? offered) {
    final requested = form.requestedItem;
    final title = WdText.body.copyWith(
      fontWeight: FontWeight.w700,
      color: WdColors.navy,
    );
    final hasImage = offered != null && offered.image.isNotEmpty;
    return _FormPanel(
      children: [
        Text('Pakaian yang kamu tawarkan', style: title),
        CappedAspectBox(
          child: CustomPaint(
            foregroundPainter: offered == null
                ? _DashedBorderPainter(color: WdColors.navyAlpha(0.2))
                : null,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: context.sw.photo(WdColors.cream),
                borderRadius: BorderRadius.circular(12),
                border: offered == null
                    ? null
                    : Border.all(
                        color: context.sw.border(WdColors.navyAlpha(0.2)),
                      ),
              ),
              alignment: Alignment.center,
              padding: hasImage ? EdgeInsets.zero : const EdgeInsets.all(16),
              child: offered == null
                  ? const Text(
                      'Pilih pakaian dari lemarimu. Pakaian yang sedang dipakai request aktif tidak bisa dipilih.',
                      textAlign: TextAlign.center,
                      style: WdText.small,
                    )
                  : hasImage
                  ? WardrobeImage(
                      url: offered.image,
                      semanticLabel: offered.name,
                    )
                  : Text(
                      offered.name,
                      textAlign: TextAlign.center,
                      style: WdText.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: WdColors.navy,
                      ),
                    ),
            ),
          ),
        ),
        const Center(
          child: SvgStrokeIcon(SvgStrokeIcon.swapVertical, size: 24),
        ),
        Text('Pakaian yang kamu dapat', style: title),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SrColors.border),
          ),
          child: Row(
            children: [
              SwapThumb(item: requested, size: ThumbSize.xl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      requested?.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WdText.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: WdColors.navy,
                      ),
                    ),
                    Text(requested?.formMeta ?? '', style: WdText.small),
                    if ((requested?.owner ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'milik '),
                            TextSpan(text: '@${requested!.owner}'),
                          ],
                        ),
                        style: WdText.small.copyWith(
                          fontWeight: FontWeight.w600,
                          color: WdColors.plum,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Panel kanan: pilihan pakaian & pesan.
  Widget _infoPanel(SwapFormContext form) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: WdColors.navyAlpha(0.15)),
    );
    final focus = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: WdColors.plum, width: 1.5),
    );
    final error = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: WdColors.berry),
    );
    InputDecoration decoration({String? hint}) => InputDecoration(
      isDense: true,
      filled: true,
      // Warna isi dari inputDecorationTheme (putih; tema pink: #FFF0F2).
      hintText: hint,
      hintStyle: WdText.body.copyWith(color: WdColors.placeholder),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: border,
      enabledBorder: border,
      focusedBorder: focus,
      errorBorder: error,
      focusedErrorBorder: error,
    );
    return _FormPanel(
      children: [
        Text(
          'Informasi request',
          style: WdText.body.copyWith(
            fontWeight: FontWeight.w700,
            color: WdColors.navy,
          ),
        ),
        _Field(
          label: 'Pakaian yang kamu tawarkan',
          required: true,
          error: _offerError,
          child: DropdownButtonFormField<int?>(
            initialValue: _offeredId,
            isExpanded: true,
            decoration: decoration().copyWith(
              enabledBorder: _offerError != null ? error : border,
            ),
            style: WdText.body.copyWith(color: WdColors.navy),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Pilih pakaian'),
              ),
              for (final item in form.offerableItems)
                DropdownMenuItem<int?>(
                  value: item.id,
                  child: Text(item.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: _saving
                ? null
                : (value) => setState(() {
                    _offeredId = value;
                    _offerError = null;
                  }),
          ),
        ),
        _Field(
          label: 'Pesan',
          error: _messageError,
          child: TextField(
            controller: _message,
            minLines: 4,
            maxLines: 8,
            enabled: !_saving,
            style: WdText.body.copyWith(color: WdColors.navy),
            decoration: decoration(
              hint: 'Ceritakan kenapa kamu tertarik, kondisi pakaianmu, atau ajak ngobrol soal ukuran...',
            ),
          ),
        ),
        if (!form.hasOfferable)
          Text.rich(
            const TextSpan(
              children: [
                TextSpan(
                  text: 'Belum ada pakaian yang bisa ditawarkan. Tambahkan pakaian ke ',
                ),
                TextSpan(
                  text: 'Wardrobe Digital',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: WdColors.plum,
                    decoration: TextDecoration.underline,
                    decorationColor: WdColors.plum,
                  ),
                ),
                TextSpan(
                  text: ' atau selesaikan request aktif yang sedang memakai pakaianmu.',
                ),
              ],
            ),
            style: WdText.small.copyWith(height: 18 / 12),
          ),
      ],
    );
  }
}

/// Panel putih di dalam form (.sw-fpanel).
class _FormPanel extends StatelessWidget {
  const _FormPanel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Label + input + pesan error (.sw-ffield).
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.child,
    this.required = false,
    this.error,
  });

  final String label;
  final Widget child;
  final bool required;
  final String? error;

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
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(error!, style: WdText.small.copyWith(color: WdColors.berry)),
        ],
      ],
    );
  }
}

/// Garis tepi putus-putus (.sw-fpreview: border 1px dashed).
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 5), paint);
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}

/// Indikator memuat (.sw-fmodal__loading).
class _LoadingPill extends StatelessWidget {
  const _LoadingPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: WdColors.navyAlpha(0.45),
            offset: const Offset(0, 18),
            blurRadius: 40,
            spreadRadius: -18,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: WdColors.plum,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Memuat form…',
            style: WdText.body.copyWith(
              fontWeight: FontWeight.w600,
              color: WdColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}
