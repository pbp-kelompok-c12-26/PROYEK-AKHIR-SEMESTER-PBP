import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/wardrobe_api.dart';
import '../logic/wardrobe_logic.dart';
import '../models/choices.dart';
import '../models/clothing_item.dart';
import '../state/wardrobe_provider.dart';
import '../wardrobe_theme.dart';
import '../widgets/common.dart';
import '../widgets/form_parts.dart';
import '../widgets/wardrobe_image.dart';
import '../../theme/pink_theme.dart';

/// Form tambah / edit outfit (partials/outfit_form_modal.html):
/// nama, deskripsi, dan 1–5 pakaian dari lemari sendiri.
class OutfitFormScreen extends StatefulWidget {
  const OutfitFormScreen({this.outfit, this.initialItemId, super.key});

  final Outfit? outfit;

  /// Pakaian yang langsung terpilih (tombol "Pakai untuk Outfit" di detail pakaian).
  final int? initialItemId;

  @override
  State<OutfitFormScreen> createState() => _OutfitFormScreenState();
}

class _OutfitFormScreenState extends State<OutfitFormScreen> {
  late final _name = TextEditingController(text: widget.outfit?.name ?? '');
  late final _description = TextEditingController(
    text: widget.outfit?.description ?? '',
  );
  final _scroll = ScrollController();
  final Set<int> _selected = {};

  Map<String, String> _errors = const {};
  String? _alert;
  bool _submitting = false;

  bool get _editing => widget.outfit != null;

  @override
  void initState() {
    super.initState();
    final provider = context.read<WardrobeProvider>();
    if (widget.outfit != null) {
      _selected.addAll(widget.outfit!.items.map((item) => item.id));
    } else if (widget.initialItemId != null &&
        provider.itemById(widget.initialItemId!) != null) {
      // Hanya kalau pakaian itu ada di lemari user (sama dengan views.outfit_create).
      _selected.add(widget.initialItemId!);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Jumlah pilihan yang masih ada di daftar. Pakaian yang hilang dari lemari
  /// saat form terbuka (mis. ditawarkan di Items for Swap dari perangkat lain)
  /// tidak ikut dihitung, supaya angka di form sama dengan yang dikirim.
  int _selectedCount(List<OutfitItem> options) =>
      options.where((item) => _selected.contains(item.id)).length;

  void _toggle(int id, List<OutfitItem> options) {
    setState(() {
      // Bersihkan pilihan yang sudah tidak ada di daftar.
      _selected.retainAll(options.map((item) => item.id));
      if (!_selected.remove(id)) {
        if (_selected.length >= WardrobeChoices.maxOutfitItems) return;
        _selected.add(id);
      }
      _errors = Map.of(_errors)..remove('item_ids');
    });
  }

  Future<void> _submit(List<OutfitItem> options) async {
    FocusScope.of(context).unfocus();
    final errors = validateOutfitForm(
      name: _name.text,
      selectedCount: _selectedCount(options),
    );
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _alert = 'Periksa kembali isian yang ditandai.';
      });
      _scrollToTop();
      return;
    }
    // Urutan pakaian mengikuti urutan di daftar pilihan (seperti checkbox di website).
    final itemIds = [
      for (final item in options)
        if (_selected.contains(item.id)) item.id,
    ];
    setState(() {
      _submitting = true;
      _alert = null;
      _errors = const {};
    });
    final navigator = Navigator.of(context);
    try {
      final message = await context.read<WardrobeProvider>().saveOutfit(
        existing: widget.outfit,
        name: _name.text.trim(),
        description: _description.text.trim(),
        itemIds: itemIds,
      );
      if (!mounted) return;
      navigator.pop(message);
    } on ApiException catch (error) {
      _showServerError(error.message, error.fieldErrors);
    } on NetworkException {
      _showServerError(
        'Gagal menyimpan. Periksa koneksi lalu coba lagi.',
        const {},
      );
    } on SessionExpiredException catch (error) {
      _showServerError(error.message, const {});
    } catch (_) {
      // Balasan server tidak terduga (mis. bukan JSON): jangan diam saja.
      _showServerError('Terjadi kesalahan. Coba lagi.', const {});
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showServerError(String message, Map<String, String> fields) {
    if (!mounted) return;
    setState(() {
      _alert = message;
      _errors = fields;
    });
    showWardrobeToast(context, message);
    _scrollToTop();
  }

  void _scrollToTop() {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WardrobeProvider>();
    final options = eligibleOutfitItems(provider.items, editing: widget.outfit);
    final width = MediaQuery.sizeOf(context).width;
    final twoColumns = width >= WdBreakpoints.lg;

    final infoPanel = WdPanel(
      title: 'Informasi outfit',
      children: [
        LabeledField(
          label: 'Nama outfit',
          required: true,
          error: _errors['name'],
          child: TextField(
            controller: _name,
            maxLength: maxNameLength,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            style: WdText.body.copyWith(color: WdColors.navy),
            onChanged: (_) {
              if (_errors.containsKey('name')) {
                setState(() => _errors = Map.of(_errors)..remove('name'));
              }
            },
            decoration: wardrobeInputDecoration(
              hint: 'Contoh: Casual Kampus',
              hasError: _errors['name'] != null,
            ),
          ),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Deskripsi',
          error: _errors['description'],
          child: TextField(
            controller: _description,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            style: WdText.body.copyWith(color: WdColors.navy),
            decoration: wardrobeInputDecoration(
              hint: 'Cocok dipakai ke mana? Ceritakan sedikit tentang outfit ini...',
            ),
          ),
        ),
      ],
    );

    final pickPanel = WdPanel(
      title: 'Pilih pakaian',
      titleRequired: true,
      trailing: _Counter(count: _selectedCount(options)),
      children: [
        Transform.translate(
          offset: const Offset(0, -8),
          child: const Text(
            'Pilih 1 sampai ${WardrobeChoices.maxOutfitItems} pakaian dari lemarimu.',
            style: WdText.small,
          ),
        ),
        if (_errors['item_ids'] != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _errors['item_ids']!,
              style: WdText.small.copyWith(color: WdColors.berry),
            ),
          ),
        const SizedBox(height: 8),
        if (options.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.sw.info(WdColors.cream),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              children: [
                Text(
                  'Lemarimu masih kosong',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    color: WdColors.navy,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Tambahkan pakaian dulu, baru padu-padankan jadi outfit.',
                  textAlign: TextAlign.center,
                  style: WdText.small,
                ),
              ],
            ),
          )
        else
          _PickGrid(
            columns: width >= WdBreakpoints.sm ? 3 : 2,
            children: [
              for (final item in options)
                _PickCard(
                  item: item,
                  status: provider.statusOf(item.id),
                  selected: _selected.contains(item.id),
                  disabled:
                      !_selected.contains(item.id) &&
                      _selectedCount(options) >= WardrobeChoices.maxOutfitItems,
                  onTap: () => _toggle(item.id, options),
                ),
            ],
          ),
      ],
    );

    return WardrobeFormShell(
      title: _editing
          ? 'Edit ${widget.outfit!.name}'
          : 'Padu-padan outfit baru',
      alert: _alert,
      scrollController: _scroll,
      submitting: _submitting,
      submitEnabled: options.isNotEmpty,
      submitLabel: _editing ? 'Simpan perubahan' : 'Simpan outfit',
      onSubmit: () => _submit(options),
      panels: [
        if (twoColumns)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: infoPanel),
              const SizedBox(width: 16),
              Expanded(flex: 3, child: pickPanel),
            ],
          )
        else ...[
          infoPanel,
          const SizedBox(height: 16),
          pickPanel,
        ],
      ],
    );
  }
}

/// "2/5 dipilih" (.wd-pick__counter), angka beranimasi saat berubah.
class _Counter extends StatelessWidget {
  const _Counter({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: WdColors.blush,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Text('$count', key: ValueKey(count), style: WdText.label),
          ),
          const Text(
            '/${WardrobeChoices.maxOutfitItems} dipilih',
            style: WdText.label,
          ),
        ],
      ),
    );
  }
}

class _PickGrid extends StatelessWidget {
  const _PickGrid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const gap = 12.0;
    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += columns) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) const SizedBox(width: gap),
                Expanded(
                  child: start + c < children.length
                      ? children[start + c]
                      : const SizedBox(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// Kartu pilihan pakaian (.wd-pick): terpilih = garis plum + tanda centang;
/// sudah 5 terpilih = kartu lain redup dan tidak bisa dipilih.
class _PickCard extends StatelessWidget {
  const _PickCard({
    required this.item,
    required this.status,
    required this.selected,
    required this.disabled,
    required this.onTap,
  });

  final OutfitItem item;
  final String status;
  final bool selected;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: selected,
      enabled: !disabled,
      label: item.name,
      child: GestureDetector(
        onTap: disabled ? null : onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: disabled ? 0.4 : 1,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 150),
            scale: selected ? 0.97 : 1,
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: context.sw.info(WdColors.cream),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? WdColors.plum : Colors.transparent,
                      width: 2,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: WdColors.plum.withValues(alpha: 0.2),
                              spreadRadius: 3,
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AspectRatio(
                        aspectRatio: 1,
                        child: WardrobeImage(url: item.imageUrl),
                      ),
                      Container(
                        color: context.sw.surface(WdColors.white),
                        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: WdText.label,
                            ),
                            Text(item.categoryLabel, style: WdText.tiny),
                            if (status.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              StatusBadge(status),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    scale: selected ? 1 : 0,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                        border: Border.all(color: WdColors.navyAlpha(0.2)),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: WdColors.plum,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
