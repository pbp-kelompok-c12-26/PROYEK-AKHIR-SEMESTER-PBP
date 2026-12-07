import 'package:flutter/material.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../data/swap_request_repository.dart';
import '../logic/swap_request_logic.dart';
import '../models/swap_request.dart';
import '../state/swap_unread_counter.dart';
import '../swap_request_routes.dart';
import '../widgets/bulk_toolbar.dart';
import '../widgets/request_row.dart';
import '../widgets/swap_banner.dart';
import '../widgets/swap_dialogs.dart';
import '../widgets/swap_parts.dart';
import '../../widgets/site_footer.dart';

/// Halaman "Permintaan Swap" (templates/swap_requests/index.html):
/// banner ringkasan, tab Request masuk / Request kamu, filter status,
/// dan hapus banyak request.
class SwapRequestsHomeScreen extends StatefulWidget {
  const SwapRequestsHomeScreen({this.repository, super.key});

  /// Untuk test; default memakai sesi login aplikasi.
  final SwapRequestRepository? repository;

  @override
  State<SwapRequestsHomeScreen> createState() => _SwapRequestsHomeScreenState();
}

class _SwapRequestsHomeScreenState extends State<SwapRequestsHomeScreen> {
  late final SwapRequestRepository _repository =
      widget.repository ?? swapRepositoryOf(context);

  List<SwapRequest> _all = const [];
  bool _loading = true;
  bool _loaded = false;
  String? _error;

  SwapTab _tab = SwapTab.masuk;
  String _status = '';
  bool _selectionMode = false;
  final Set<int> _selected = {};
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    SwapRequestNav.reloadSignal.addListener(_load);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    SwapRequestNav.reloadSignal.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final all = await _repository.fetchAll();
      if (!mounted) return;
      setState(() {
        _all = all;
        _loaded = true;
        _loading = false;
        // Request yang sudah tidak tampil tidak boleh tetap terpilih.
        _selected.removeWhere((id) => !all.any((s) => s.id == id));
      });
      SwapUnreadCounter.instance.value = unreadTotal(all);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = swapErrorMessage(error);
      });
      // Sudah ada data: tetap tampilkan data lama + toast. Belum ada data:
      // tampilkan kotak gagal muat (kecuali sesi habis -> halaman Login).
      if (_loaded || error is SessionExpiredException) {
        await handleSwapError(context, error);
      }
    }
  }

  void _setTab(SwapTab tab) {
    if (tab == _tab) return;
    setState(() {
      _tab = tab;
      _status = '';
      _resetSelection();
    });
  }

  void _setStatus(String status) {
    setState(() {
      _status = status;
      _resetSelection();
    });
  }

  void _resetSelection() {
    _selectionMode = false;
    _selected.clear();
  }

  List<SwapRequest> get _incoming =>
      incomingOf(_all)
          .where((s) => _status.isEmpty || s.status == _status)
          .toList();

  List<SwapRequest> get _outgoing => newestFirst(
    outgoingOf(_all).where((s) => _status.isEmpty || s.status == _status),
  );

  /// Request yang tampil dan boleh dipilih (Awaiting exchange tidak bisa).
  List<int> get _selectable => (_tab == SwapTab.masuk ? _incoming : _outgoing)
      .where((s) => s.status != SwapStatus.awaiting)
      .map((s) => s.id)
      .toList();

  void _toggle(int id, bool selected) {
    setState(() => selected ? _selected.add(id) : _selected.remove(id));
  }

  Future<void> _bulkDelete() async {
    if (_selected.isEmpty || _deleting) return;
    final ok = await showBulkDeleteDialog(
      context,
      count: _selected.length,
      effect: bulkDeleteEffect(_tab),
    );
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    try {
      final processed = await _repository.bulkDelete(_selected.toList());
      if (!mounted) return;
      showWardrobeToast(context, bulkDeleteMessage(processed));
      setState(_resetSelection);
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

  Future<void> _openGroup(IncomingGroup group) async {
    final item = group.item;
    if (item == null) return;
    await openItemRequests(context, itemId: item.id, cycle: group.cycleParam);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: WdColors.berry,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        children: [
          SwapHoloBanner(
            summary: summaryRows(_all),
            onExplore: () => SwapRequestNav.goToExplore(context),
          ),
          const SizedBox(height: 24),
          _Tabs(tab: _tab, onChanged: _setTab),
          const SizedBox(height: 24),
          _Filters(
            filters: filtersFor(_tab),
            value: _status,
            onChanged: _setStatus,
          ),
          const SizedBox(height: 24),
          ..._content(),
          const SiteFooter(sidePadding: false),
        ],
      ),
    );
  }

  List<Widget> _content() {
    if (!_loaded) {
      if (_loading) {
        return const [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          ),
        ];
      }
      return [
        EmptyState(
          title: 'Permintaan swap belum bisa dimuat',
          text: _error ?? 'Terjadi kesalahan. Coba lagi.',
          action: HoloButton(
            label: 'Coba lagi',
            icon: Icons.refresh_rounded,
            onPressed: _load,
          ),
        ),
      ];
    }

    if (_tab == SwapTab.masuk) {
      final groups = groupIncoming(_incoming);
      if (groups.isEmpty) {
        return [
          SwapListBox(
            children: [
              SwapEmpty(
                title:
                    'Belum ada request masuk${_status.isNotEmpty ? ' dengan status ini' : ''}.',
                text: 'Tawarkan pakaian di Item Swap Saya supaya orang lain bisa mengajukan swap.',
              ),
            ],
          ),
        ];
      }
      return [
        _toolbar(),
        const SizedBox(height: 12),
        SwapListBox(
          children: [
            for (final group in groups)
              IncomingGroupRow(
                group: group,
                selectionMode: _selectionMode,
                selectedIds: _selected,
                onToggle: _toggle,
                onSeeAll: group.item == null ? null : () => _openGroup(group),
              ),
          ],
        ),
      ];
    }

    final outgoing = _outgoing;
    if (outgoing.isEmpty) {
      return [
        SwapListBox(
          children: [
            SwapEmpty(
              title:
                  'Belum ada request${_status.isNotEmpty ? ' dengan status ini' : ''}.',
              text: 'Temukan pakaian yang kamu suka di Jelajahi, lalu ajukan swap.',
            ),
          ],
        ),
      ];
    }
    return [
      _toolbar(),
      const SizedBox(height: 12),
      SwapListBox(
        children: [
          for (final swap in outgoing)
            SwapRequestRow(
              swap: swap,
              person: swap.owner,
              giveItem: swap.offeredItem,
              getItem: swap.requestedItem,
              heading: 'Kamu menawarkan pakaian:',
              toLabel: 'kepada',
              onDetail: () => _openDetail(swap),
              selectionMode: _selectionMode,
              selected: _selected.contains(swap.id),
              onSelected: (v) => _toggle(swap.id, v),
            ),
        ],
      ),
    ];
  }

  Widget _toolbar() {
    final selectable = _selectable;
    return BulkToolbar(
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
    );
  }
}

/// Tab "Request masuk" / "Request kamu" (.sr-tabs) dengan garis bawah gradasi.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.tab, required this.onChanged});

  final SwapTab tab;
  final ValueChanged<SwapTab> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget item(SwapTab value, String label) {
      final active = value == tab;
      return InkWell(
        onTap: () => onChanged(value),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            label,
            style: WdText.body.copyWith(
              fontSize: 16,
              height: 24 / 16,
              fontWeight: FontWeight.w700,
              color: active ? WdColors.navy : WdColors.slate,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: SrColors.border)),
      ),
      child: Row(
        children: [
          for (final (value, label) in const [
            (SwapTab.masuk, 'Request masuk'),
            (SwapTab.kamu, 'Request kamu'),
          ]) ...[
            Stack(
              clipBehavior: Clip.none,
              children: [
                item(value, label),
                if (value == tab)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -1,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        gradient: WdGradients.stripe,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 24),
          ],
        ],
      ),
    );
  }
}

/// Filter status (.sr-filters / .sr-filter).
class _Filters extends StatelessWidget {
  const _Filters({
    required this.filters,
    required this.value,
    required this.onChanged,
  });

  final List<(String, String)> filters;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (status, label) in filters)
          _FilterPill(
            label: label,
            active: status == value,
            onTap: () => onChanged(status),
          ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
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
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: active ? null : WdColors.white,
            gradient: active ? SrColors.filterActive : null,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active ? Colors.transparent : SrColors.filterBorder,
            ),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: WdText.small.copyWith(
                fontWeight: FontWeight.w600,
                color: active ? WdColors.white : WdColors.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
