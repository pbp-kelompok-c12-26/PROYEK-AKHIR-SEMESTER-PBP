import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/wardrobe_logic.dart';
import '../models/clothing_item.dart';
import '../state/wardrobe_provider.dart';
import '../wardrobe_routes.dart';
import '../wardrobe_theme.dart';
import '../widgets/action_runner.dart';
import '../widgets/common.dart';
import '../widgets/delete_dialog.dart';
import '../widgets/holo.dart';
import '../widgets/wardrobe_image.dart';
import '../../theme/pink_theme.dart';
import 'item_detail_screen.dart' show NoteBox;

/// Detail outfit (templates/digital_wardrobe/outfit_detail.html): daftar pakaian
/// beserta statusnya dan jumlah jadwal di Kalender Outfit.
class OutfitDetailScreen extends StatefulWidget {
  const OutfitDetailScreen({required this.outfitId, super.key});

  final int outfitId;

  @override
  State<OutfitDetailScreen> createState() => _OutfitDetailScreenState();
}

class _OutfitDetailScreenState extends State<OutfitDetailScreen> {
  /// Data terakhir yang tampil, dipakai selama hapus optimistic berjalan
  /// (outfit sudah hilang dari daftar, tetapi halaman ini belum ditutup).
  Outfit? _lastOutfit;
  bool _closing = false;

  int get outfitId => widget.outfitId;

  Future<void> _delete(
    BuildContext context,
    WardrobeProvider provider,
    Outfit outfit,
  ) async {
    final navigator = Navigator.of(context);
    final schedule = provider.wardrobeContext.scheduleOf(outfit.id);
    final ok = await confirmDeleteOutfit(
      context,
      name: outfit.name,
      upcoming: schedule.upcoming,
      history: schedule.history,
    );
    if (!ok || !context.mounted) return;
    final success = await runWardrobeAction(
      context,
      () => provider.deleteOutfit(outfit),
    );
    if (success) {
      _closing = true;
      provider.setTab(1); // website kembali ke ?tab=outfit
      navigator.maybePop();
    }
  }

  Future<void> _edit(BuildContext context, Outfit outfit) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = await WardrobeRoutes.openOutfitForm(
      context,
      outfit: outfit,
    );
    if (message != null) showWardrobeToastOn(messenger, message);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WardrobeProvider>();
    final current = provider.outfitById(outfitId);
    if (current != null) _lastOutfit = current;
    final deleting = _closing || provider.isRemoving('outfit-$outfitId');
    final outfit = current ?? (deleting ? _lastOutfit : null);

    return Scaffold(
      backgroundColor: context.sw.page(WdColors.cream),
      body: SafeArea(
        child: outfit == null
            ? _buildMissing(provider)
            : RefreshIndicator(
                color: WdColors.berry,
                onRefresh: provider.refresh,
                child: LayoutBuilder(
                  builder: (context, constraints) => _buildBody(
                    context,
                    provider,
                    outfit,
                    constraints.maxWidth,
                  ),
                ),
              ),
      ),
    );
  }

  /// Outfit tidak ada di daftar. Kalau lemari masih dimuat pertama kali
  /// (mis. dibuka dari Kalender Outfit), tampilkan loading dulu, bukan
  /// "Outfit tidak ditemukan".
  Widget _buildMissing(WardrobeProvider provider) {
    if (!provider.hasData && provider.error == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return _NotFound(onBack: () => Navigator.of(context).maybePop());
  }

  Widget _buildBody(
    BuildContext context,
    WardrobeProvider provider,
    Outfit outfit,
    double width,
  ) {
    final horizontal = width >= WdBreakpoints.sm ? 24.0 : 16.0;
    final summary = provider.summaryOf(outfit);
    final items = outfit.items;
    final note = outfitItemsNote(summary);
    final columns = width >= WdBreakpoints.lg
        ? 5
        : (width >= WdBreakpoints.sm ? 3 : 2);

    final actions = Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        WdButton.danger(
          label: 'Hapus',
          wide: true,
          onPressed: () => _delete(context, provider, outfit),
        ),
        HoloButton(
          label: 'Edit',
          icon: Icons.edit_outlined,
          onPressed: () => _edit(context, outfit),
        ),
      ],
    );

    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(outfit.name, style: WdText.pageTitle),
        const SizedBox(height: 4),
        Text(
          'Dibuat pada: ${formatTanggal(outfit.createdAt)} · ${items.length} pakaian',
          style: WdText.body.copyWith(fontStyle: FontStyle.italic),
        ),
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
                const BackLink(label: 'Kembali ke koleksi outfit'),
                const SizedBox(height: 24),
                if (width >= WdBreakpoints.sm)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: title),
                      const SizedBox(width: 16),
                      actions,
                    ],
                  )
                else ...[
                  title,
                  const SizedBox(height: 16),
                  actions,
                ],
                const SizedBox(height: 24),
                NoteBox(
                  text: outfit.description,
                  emptyText: 'Belum ada catatan untuk outfit ini.',
                  compact: true,
                ),
                const SizedBox(height: 24),
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    gradient: WdGradients.hero,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: WdShadows.hero,
                  ),
                  child: Stack(
                    children: [
                      const Positioned.fill(child: HoloBackground()),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Isi outfit',
                              style: WdText.title.copyWith(
                                color: WdColors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (note.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Text(
                                  note,
                                  style: WdText.small.copyWith(
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              )
                            else
                              const SizedBox(height: 12),
                            if (items.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: context.sw.surface(WdColors.white),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Column(
                                  children: [
                                    Text(
                                      'Pakaian di outfit ini sudah dihapus dari lemari',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w700,
                                        color: WdColors.navy,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Edit outfit untuk memilih pakaian baru.',
                                      textAlign: TextAlign.center,
                                      style: WdText.small,
                                    ),
                                  ],
                                ),
                              )
                            else
                              _TileGrid(
                                columns: columns,
                                children: [
                                  for (var i = 0; i < items.length; i++)
                                    _OutfitTile(
                                      item: items[i],
                                      status: provider.statusOf(items[i].id),
                                      onOpen: () =>
                                          WardrobeRoutes.openItemDetail(
                                            context,
                                            items[i].id,
                                          ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const gap = 16.0;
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

/// Satu pakaian di "Isi outfit" (.wd-tile). Pakaian berstatus tidak bisa dibuka.
class _OutfitTile extends StatelessWidget {
  const _OutfitTile({
    required this.item,
    required this.status,
    required this.onOpen,
  });

  final OutfitItem item;
  final String status;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final hasStatus = status.isNotEmpty;
    return Material(
      color: context.sw.surface(WdColors.white),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: hasStatus ? null : onOpen,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      WardrobeImage(
                        url: item.imageUrl,
                        semanticLabel: item.name,
                        opacity: hasStatus ? 0.6 : 1,
                      ),
                      if (hasStatus)
                        Positioned(
                          left: 6,
                          right: 6,
                          bottom: 6,
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: StatusBadge(status),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                  item.name,
                  style: WdText.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: hasStatus ? WdColors.slate : WdColors.navy,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                child: Text(
                  '${item.categoryLabel} · ${item.sizeLabel}',
                  style: WdText.small,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BackLink(label: 'Kembali ke koleksi outfit'),
          const SizedBox(height: 24),
          EmptyState(
            title: 'Outfit tidak ditemukan',
            text: 'Outfit ini mungkin sudah dihapus.',
            action: WdButton.outline(label: 'Kembali', onPressed: onBack),
          ),
        ],
      ),
    );
  }
}
