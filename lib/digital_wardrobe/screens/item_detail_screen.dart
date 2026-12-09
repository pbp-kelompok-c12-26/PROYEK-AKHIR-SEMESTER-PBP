import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/wardrobe_api.dart';
import '../logic/wardrobe_logic.dart';
import '../models/clothing_item.dart';
import '../state/wardrobe_provider.dart';
import '../wardrobe_routes.dart';
import '../wardrobe_theme.dart';
import '../widgets/action_runner.dart';
import '../widgets/common.dart';
import '../widgets/delete_dialog.dart';
import '../widgets/holo.dart';
import '../widgets/item_card.dart';
import '../widgets/wardrobe_image.dart';
import '../../theme/pink_theme.dart';

/// Detail satu pakaian (templates/digital_wardrobe/item_detail.html).
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({required this.itemId, super.key});

  final int itemId;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  bool _closing = false;

  /// Sedang memuat dari server (untuk membedakan "masih memuat" dan "gagal").
  bool _loading = true;

  /// Pesan kalau pakaian belum ada di perangkat dan gagal dimuat (offline).
  String? _loadError;

  /// Data terakhir yang tampil. Dipakai selama hapus optimistic berjalan
  /// (pakaian sudah hilang dari daftar, tetapi halaman ini belum ditutup).
  ClothingItem? _lastItem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  /// Ambil versi terbaru dari server. Pakaian yang sudah dihapus / sedang
  /// ditawarkan tidak punya halaman detail: kembali ke lemari dengan pesan
  /// (sama seperti redirect di views.item_detail).
  Future<void> _reload() async {
    final provider = context.read<WardrobeProvider>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final cached = provider.itemById(widget.itemId);
    if (mounted) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final item = await provider.reloadItem(widget.itemId);
      if (item == null && mounted) {
        final name = cached?.name ?? 'Pakaian ini';
        final listed = provider.wardrobeContext.listedItemIds.contains(
          widget.itemId,
        );
        _close(
          messenger,
          listed
              ? listedMessageTemplate.replaceAll('{name}', name)
              : '"$name" sudah dihapus dari lemarimu.',
        );
      }
    } on NetworkException catch (error) {
      // Offline: tetap tampilkan data cache. Kalau tidak ada cache, tampilkan
      // pesan + tombol Coba lagi (bukan spinner tanpa akhir).
      if (cached == null) _loadError = error.message;
    } on SessionExpiredException {
      // Diurus provider (kembali ke Login).
    } on ApiException catch (error) {
      if (cached == null) _loadError = error.message;
      showWardrobeToastOn(messenger, error.message);
    } catch (_) {
      if (cached == null) _loadError = 'Gagal memuat pakaian. Coba lagi.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _close(ScaffoldMessengerState? messenger, String message) {
    if (_closing || !mounted) return;
    _closing = true;
    Navigator.of(context).maybePop();
    showWardrobeToastOn(messenger, message);
  }

  Future<void> _delete(ClothingItem item, int outfitCount) async {
    final provider = context.read<WardrobeProvider>();
    final navigator = Navigator.of(context);
    final ok = await confirmDeleteItem(
      context,
      name: item.name,
      outfitCount: outfitCount,
    );
    if (!ok || !mounted) return;
    final success = await runWardrobeAction(
      context,
      () => provider.deleteItem(item),
    );
    if (success) {
      _closing = true;
      navigator.maybePop();
    }
  }

  Future<void> _edit(ClothingItem item) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = await WardrobeRoutes.openItemForm(context, item: item);
    if (message != null) showWardrobeToastOn(messenger, message);
  }

  Future<void> _useForOutfit(ClothingItem item) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = await WardrobeRoutes.openOutfitForm(
      context,
      initialItemId: item.id,
    );
    if (message != null) showWardrobeToastOn(messenger, message);
  }

  void _openPhoto(ClothingItem item) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black.withValues(alpha: 0.9),
        pageBuilder: (context, _, _) => _PhotoViewer(item: item),
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WardrobeProvider>();
    final current = provider.itemById(widget.itemId);
    if (current != null) _lastItem = current;
    // Saat hapus optimistic berjalan, pakaian sudah hilang dari daftar:
    // tetap tampilkan data terakhir sampai halaman ini ditutup.
    final deleting = _closing || provider.isRemoving('item-${widget.itemId}');
    final item = current ?? (deleting ? _lastItem : null);

    return Scaffold(
      backgroundColor: context.sw.page(WdColors.cream),
      body: SafeArea(
        child: item == null
            ? _buildMissing()
            : RefreshIndicator(
                color: WdColors.berry,
                onRefresh: _reload,
                child: LayoutBuilder(
                  builder: (context, constraints) =>
                      _buildBody(provider, item, constraints.maxWidth),
                ),
              ),
      ),
    );
  }

  /// Pakaian belum ada di perangkat: loading, atau pesan + Coba lagi.
  Widget _buildMissing() {
    final error = _loadError;
    if (error == null || _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: EmptyState(
          title: 'Pakaian belum bisa dimuat',
          text: error,
          action: HoloButton(
            label: 'Coba lagi',
            icon: Icons.refresh_rounded,
            onPressed: _reload,
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    WardrobeProvider provider,
    ClothingItem item,
    double width,
  ) {
    final locked = provider.isLocked(item.id);
    final itemOutfits = outfitsUsingItem(item.id, provider.outfits);
    final horizontal = width >= WdBreakpoints.sm ? 24.0 : 16.0;
    final wide = width >= WdBreakpoints.lg;

    final photo = GestureDetector(
      onTap: () => _openPhoto(item),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Hero(
            tag: ItemCard.heroTag(item.id),
            child: ColoredBox(
              color: context.sw.photo(WdColors.white),
              child: WardrobeImage(
                url: item.imageUrl,
                semanticLabel: item.name,
              ),
            ),
          ),
        ),
      ),
    );

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _Spec(label: 'Kategori', value: item.categoryLabel),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Spec(label: 'Ukuran', value: item.sizeLabel),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Spec(label: 'Gender', value: item.genderLabel),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _Spec(label: 'Warna', value: item.colorLabel),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Spec(label: 'Kondisi', value: item.conditionLabel),
            ),
          ],
        ),
        const SizedBox(height: 16),
        NoteBox(
          text: item.description,
          emptyText: 'Belum ada catatan untuk pakaian ini.',
        ),
        const SizedBox(height: 16),
        _WornBox(
          lastWorn: formatTanggal(item.lastWornDate),
          outfits: itemOutfits,
          onOpenOutfit: (outfit) =>
              WardrobeRoutes.openOutfitDetail(context, outfit.id),
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Tooltip(
              message: locked
                  ? 'Batalkan swap request aktif terlebih dahulu'
                  : 'Hapus pakaian',
              child: WdButton.danger(
                label: 'Hapus',
                wide: true,
                locked: locked,
                onPressed: () => _delete(item, itemOutfits.length),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 12,
                children: [
                  HoloButton(
                    label: 'Pakai untuk Outfit',
                    icon: Icons.checkroom_outlined,
                    onPressed: () => _useForOutfit(item),
                  ),
                  Tooltip(
                    message: locked
                        ? 'Batalkan swap request aktif terlebih dahulu'
                        : 'Edit pakaian',
                    child: HoloButton(
                      label: 'Edit',
                      icon: Icons.edit_outlined,
                      locked: locked,
                      onPressed: () => _edit(item),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (locked) ...[
          const SizedBox(height: 12),
          Text(
            'Pakaian ini sedang dipakai dalam swap request. Batalkan request aktif '
            'terlebih dahulu sebelum mengedit, menghapus, atau menawarkannya di Items for Swap.',
            style: WdText.small.copyWith(color: WdColors.berry),
          ),
        ],
      ],
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(horizontal, 16, horizontal, 40),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1216),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BackLink(label: 'Kembali ke lemari'),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(item.name, style: WdText.pageTitle),
                    if (item.isListedForSwap)
                      const StatusPill('Listed for Swap')
                    else if (locked)
                      const StatusPill('Pakaian sedang ditawarkan'),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Ditambahkan pada: ${formatTanggal(item.createdAt)}',
                  style: WdText.body.copyWith(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 24),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: photo),
                      const SizedBox(width: 32),
                      Expanded(child: info),
                    ],
                  )
                else ...[
                  photo,
                  const SizedBox(height: 24),
                  info,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Spec extends StatelessWidget {
  const _Spec({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: WdText.tiny),
          Text(
            value,
            style: WdText.body.copyWith(
              color: WdColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kotak catatan/deskripsi (.wd-note).
class NoteBox extends StatelessWidget {
  const NoteBox({
    required this.text,
    required this.emptyText,
    this.compact = false,
    super.key,
  });

  final String text;
  final String emptyText;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 0 : 112),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.06))),
      ),
      child: text.isEmpty
          ? Text(
              emptyText,
              style: WdText.body.copyWith(fontStyle: FontStyle.italic),
            )
          : Text(text, style: WdText.body.copyWith(color: WdColors.navy)),
    );
  }
}

/// Kotak "Terakhir kali dipakai" + daftar outfit (.wd-worn).
class _WornBox extends StatelessWidget {
  const _WornBox({
    required this.lastWorn,
    required this.outfits,
    required this.onOpenOutfit,
  });

  final String lastWorn;
  final List<Outfit> outfits;
  final ValueChanged<Outfit> onOpenOutfit;

  @override
  Widget build(BuildContext context) {
    final shown = outfits.take(6).toList(); // maksimal 6 outfit seperti website
    final linkStyle = WdText.small.copyWith(
      color: WdColors.plum,
      fontWeight: FontWeight.w600,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: WdGradients.worn,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: WdColors.lilac.withValues(alpha: 0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: WdColors.plum,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lastWorn.isEmpty
                      ? 'Belum pernah dipakai'
                      : 'Terakhir kali dipakai · $lastWorn',
                  style: WdText.body.copyWith(
                    color: WdColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tambahkan outfit yang terdiri dari pakaian ini ke dalam Kalender Outfit '
                  'untuk memperbarui tanggal terakhir kali dipakai.',
                  style: WdText.small,
                ),
                if (shown.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Ada di ${outfits.length} outfit: ',
                        style: WdText.small,
                      ),
                      for (var i = 0; i < shown.length; i++) ...[
                        GestureDetector(
                          onTap: () => onOpenOutfit(shown[i]),
                          child: Text(shown[i].name, style: linkStyle),
                        ),
                        if (i < shown.length - 1)
                          const Text(', ', style: WdText.small),
                      ],
                      if (outfits.length > shown.length)
                        const Text(', …', style: WdText.small),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Foto layar penuh dengan cubit untuk zoom (InteractiveViewer) dan ketuk untuk tutup.
class _PhotoViewer extends StatelessWidget {
  const _PhotoViewer({required this.item});

  final ClothingItem item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: Hero(
                    tag: ItemCard.heroTag(item.id),
                    child: WardrobeImage(
                      url: item.imageUrl,
                      fit: BoxFit.contain,
                      semanticLabel: item.name,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: IconButton(
                tooltip: 'Tutup',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
