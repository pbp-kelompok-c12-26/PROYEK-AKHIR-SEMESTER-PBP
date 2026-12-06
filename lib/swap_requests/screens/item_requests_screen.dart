import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../data/swap_request_repository.dart';
import '../logic/swap_request_logic.dart';
import '../models/swap_request.dart';
import '../swap_request_routes.dart';
import '../widgets/bulk_toolbar.dart';
import '../widgets/request_row.dart';
import '../widgets/swap_dialogs.dart';
import '../widgets/swap_parts.dart';
import '../../theme/pink_theme.dart';

/// "Orang-orang yang tertarik dengan ..." (templates/swap_requests/item_requests.html):
/// semua request untuk satu pakaian milikku pada satu siklus listing.
class ItemRequestsScreen extends StatefulWidget {
  const ItemRequestsScreen({
    required this.itemId,
    this.cycle,
    this.repository,
    super.key,
  });

  final int itemId;

  /// Token siklus listing (?cycle=), atau 'legacy' untuk request lama.
  final String? cycle;
  final SwapRequestRepository? repository;

  @override
  State<ItemRequestsScreen> createState() => _ItemRequestsScreenState();
}

class _ItemRequestsScreenState extends State<ItemRequestsScreen> {
  late final SwapRequestRepository _repository =
      widget.repository ?? swapRepositoryOf(context);

  ItemRequestsData? _data;
  String? _error;
  bool _selectionMode = false;
  final Set<int> _selected = {};
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final data = await _repository.fetchItemRequests(
        widget.itemId,
        cycle: widget.cycle,
      );
      if (!mounted) return;
      setState(() {
        _data = data;
        _error = null;
        _selected.removeWhere((id) => !data.requests.any((s) => s.id == id));
      });
      refreshSwapBadge(context);
    } catch (error) {
      if (!mounted) return;
      if (_data == null) setState(() => _error = swapErrorMessage(error));
      await handleSwapError(context, error);
    }
  }

  Future<void> _bulkDelete() async {
    if (_selected.isEmpty || _deleting) return;
    final ok = await showBulkDeleteDialog(
      context,
      count: _selected.length,
      effect: bulkDeleteEffect(SwapTab.masuk),
    );
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    try {
      final processed = await _repository.bulkDelete(_selected.toList());
      if (!mounted) return;
      showWardrobeToast(context, bulkDeleteMessage(processed));
      setState(() {
        _selectionMode = false;
        _selected.clear();
      });
    } catch (error) {
      if (mounted) await handleSwapError(context, error);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
    await _load();
  }

  Future<void> _openDetail(SwapRequest swap) async {
    await openSwapRequestDetail(context, swap.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      backgroundColor: context.sw.page(WdColors.cream),
      body: SafeArea(
        child: RefreshIndicator(
          color: WdColors.berry,
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              const SwapBackLink(),
              const SizedBox(height: 24),
              if (data == null && _error == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 64),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (data == null)
                EmptyState(
                  title: 'Request belum bisa dimuat',
                  text: _error!,
                  action: HoloButton(
                    label: 'Coba lagi',
                    icon: Icons.refresh_rounded,
                    onPressed: () {
                      setState(() => _error = null);
                      _load();
                    },
                  ),
                )
              else ...[
                _ItemHero(item: data.item, name: data.itemName),
                const SizedBox(height: 24),
                const _Note(),
                const SizedBox(height: 24),
                ..._content(data),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(ItemRequestsData data) {
    if (data.requests.isEmpty) {
      return [
        SwapListBox(
          children: [_emptyText('Belum ada request untuk pakaian ini.')],
        ),
      ];
    }
    final selectable = data.requests
        .where((s) => s.status != SwapStatus.awaiting)
        .map((s) => s.id)
        .toList();
    final accepted = data.accepted;
    final others = data.others;
    return [
      BulkToolbar(
        selectionMode: _selectionMode,
        selectedCount: _selected.length,
        selectableCount: selectable.length,
        busy: _deleting,
        onToggleMode: () => setState(() {
          _selectionMode = !_selectionMode;
          if (!_selectionMode) _selected.clear();
        }),
        onSelectAll: (all) => setState(() {
          _selected.clear();
          if (all) _selected.addAll(selectable);
        }),
        onSubmit: _bulkDelete,
      ),
      if (accepted.isNotEmpty) ...[
        const SizedBox(height: 12),
        SwapListBox(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Request yang kamu terima',
                    style: WdText.body.copyWith(
                      fontSize: 16,
                      height: 24 / 16,
                      fontWeight: FontWeight.w800,
                      color: WdColors.navy,
                    ),
                  ),
                  const Text(
                    'Pertukaran yang sedang berjalan atau sudah selesai.',
                    style: WdText.small,
                  ),
                ],
              ),
            ),
            for (final swap in accepted) _row(swap),
          ],
        ),
      ],
      const SizedBox(height: 12),
      SwapListBox(
        children: others.isEmpty
            ? [_emptyText('Belum ada request lain untuk pakaian ini.')]
            : [for (final swap in others) _row(swap)],
      ),
    ];
  }

  Widget _row(SwapRequest swap) => SwapRequestRow(
    swap: swap,
    person: swap.requester,
    giveItem: swap.requestedItem,
    getItem: swap.offeredItem,
    heading: '${swap.requester.username} menawarkan pakaian:',
    toLabel: 'dari',
    onDetail: () => _openDetail(swap),
    selectionMode: _selectionMode,
    selected: _selected.contains(swap.id),
    onSelected: (v) =>
        setState(() => v ? _selected.add(swap.id) : _selected.remove(swap.id)),
  );

  Widget _emptyText(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Text(text, textAlign: TextAlign.center, style: WdText.body),
  );
}

/// .sr-item-hero: gradasi hologram + foto pakaian + judul.
class _ItemHero extends StatelessWidget {
  const _ItemHero({required this.item, required this.name});

  final SwapItem? item;
  final String name;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    return Container(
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
            padding: EdgeInsets.all(wide ? 28 : 20),
            child: Row(
              children: [
                SwapThumb(
                  item: item,
                  size: ThumbSize.hero,
                  side: wide ? 112 : 80,
                ),
                SizedBox(width: wide ? 24 : 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Orang-orang yang tertarik dengan $name',
                        style: WdText.heroTitle.copyWith(
                          fontSize: wide ? 30 : 20,
                          height: wide ? 36 / 30 : 28 / 20,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kamu bisa pertimbangkan tawaran dari orang-orang yang tertarik ini.',
                        style: WdText.body.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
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
}

/// Catatan biru (.sr-note).
class _Note extends StatelessWidget {
  const _Note();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.sw.info(SrColors.note),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.sw.infoBorder(WdColors.plum.withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const InfoCircleIcon(),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              const TextSpan(
                children: [
                  TextSpan(
                    text: 'Kamu bisa menerima request yang masuk. Selama ada pertukaran berstatus ',
                  ),
                  TextSpan(
                    text: 'Awaiting exchange',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: ' untuk pakaian yang sama, request lain tetap tercatat, tetapi tidak bisa diterima sampai pertukaran itu selesai atau dibatalkan bersama.',
                  ),
                ],
              ),
              style: WdText.body.copyWith(color: WdColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}
