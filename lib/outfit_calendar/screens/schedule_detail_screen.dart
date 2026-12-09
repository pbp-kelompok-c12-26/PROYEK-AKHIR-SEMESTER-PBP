import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';
import '../../widgets/app_nav.dart';
import '../../widgets/holo_banner.dart';
import '../calendar_routes.dart';
import '../data/calendar_repository.dart';
import '../models/outfit_schedule.dart';
import '../session.dart';
import '../../theme/pink_theme.dart';
import '../../widgets/not_found_view.dart';

/// Detail satu jadwal (templates/outfit_calendar/schedule_detail.html).
class ScheduleDetailScreen extends StatefulWidget {
  const ScheduleDetailScreen({
    required this.scheduleId,
    this.repository,
    super.key,
  });

  final int scheduleId;
  final CalendarRepository? repository;

  @override
  State<ScheduleDetailScreen> createState() => _ScheduleDetailScreenState();
}

class _ScheduleDetailScreenState extends State<ScheduleDetailScreen> {
  late final CalendarRepository _repo =
      widget.repository ?? CalendarRepository(context.read<CookieRequest>());

  OutfitSchedule? _schedule;
  String? _error;

  /// Server menjawab 404: jadwal sudah dihapus / tidak ada.
  bool _notFound = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final schedule = await _repo.fetchSchedule(widget.scheduleId);
      if (!mounted) return;
      setState(() {
        _schedule = schedule;
        _error = null;
        _notFound = false;
      });
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = friendlyError(error);
        _notFound = isNotFoundError(error);
      });
    }
  }

  Future<void> _edit(OutfitSchedule schedule) async {
    final saved = await openScheduleForm(
      context,
      existing: schedule,
      repository: widget.repository,
    );
    if (saved == null || !mounted) return;
    setState(() => _schedule = saved);
    showWardrobeToast(context, 'Jadwal outfit diperbarui.');
  }

  Future<void> _delete(OutfitSchedule schedule) async {
    final ok = await _confirmDelete(context, schedule);
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    final navigator = Navigator.of(context);
    try {
      await _repo.delete(schedule.id);
      navigator.pop(schedule.date);
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      if (mounted) showWardrobeToast(context, friendlyError(error));
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  void _openOutfit(int outfitId) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    AppNav.openOutfitDetail(outfitId);
  }

  @override
  Widget build(BuildContext context) {
    final schedule = _schedule;
    final sm = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    return Scaffold(
      backgroundColor: context.sw.page(WdColors.cream),
      body: SafeArea(
        child: RefreshIndicator(
          color: WdColors.berry,
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(sm ? 24 : 16, 24, sm ? 24 : 16, 40),
            children: [
              Center(
                child: ConstrainedBox(
                  // .cal-page--narrow
                  constraints: const BoxConstraints(maxWidth: 768),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _BackToCalendar(),
                      const SizedBox(height: 24),
                      if (schedule == null && _error == null)
                        const Padding(
                          padding: EdgeInsets.all(48),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (schedule == null && _notFound)
                        const NotFoundView(
                          title: 'Jadwal ini sudah tidak tersedia',
                          text:
                              'Jadwal outfit ini mungkin sudah dihapus atau '
                              'tautannya salah. Cek Kalender Outfit untuk '
                              'jadwal yang masih ada.',
                        )
                      else if (schedule == null)
                        EmptyState(
                          title: 'Jadwal belum bisa dimuat',
                          text: _error!,
                          action: HoloButton(
                            label: 'Coba lagi',
                            icon: Icons.refresh_rounded,
                            onPressed: _load,
                          ),
                        )
                      else ...[
                        HoloBanner(
                          eyebrow: formatLongDate(schedule.date),
                          title: schedule.displayName,
                          subtitle: schedule.note,
                        ),
                        const SizedBox(height: 24),
                        _WornCard(
                          schedule: schedule,
                          onOpenOutfit: _openOutfit,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            _CalButton.outline(
                              label: 'Edit jadwal',
                              onTap: () => _edit(schedule),
                            ),
                            const SizedBox(width: 12),
                            _CalButton.danger(
                              label: 'Hapus jadwal',
                              onTap: _deleting ? null : () => _delete(schedule),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// .cal-back "← Kembali ke kalender"
class _BackToCalendar extends StatelessWidget {
  const _BackToCalendar();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: () => Navigator.of(context).maybePop(),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: Text(
            '← Kembali ke kalender',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              height: 20 / 14,
              fontWeight: FontWeight.w600,
              color: WdColors.plum,
            ),
          ),
        ),
      ),
    );
  }
}

/// .cal-card.cal-worn: "Pakaian di outfit ini".
class _WornCard extends StatelessWidget {
  const _WornCard({required this.schedule, required this.onOpenOutfit});

  final OutfitSchedule schedule;
  final ValueChanged<int> onOpenOutfit;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.1))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Pakaian di outfit ini',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    height: 24 / 16,
                    fontWeight: FontWeight.w800,
                    color: WdColors.navy,
                  ),
                ),
              ),
              if (schedule.outfitDeleted)
                Text(
                  'Outfit sudah dihapus',
                  style: WdText.small.copyWith(fontWeight: FontWeight.w600),
                )
              else
                InkWell(
                  onTap: () => onOpenOutfit(schedule.outfitId!),
                  child: Text(
                    'Lihat outfit →',
                    style: WdText.small.copyWith(
                      fontWeight: FontWeight.w600,
                      color: WdColors.plum,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (schedule.items.isEmpty)
            const Text('Tidak ada pakaian tercatat.', style: WdText.body)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = sm ? 3 : 2;
                final width =
                    (constraints.maxWidth - 12 * (columns - 1)) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final entry in schedule.items)
                      SizedBox(
                        width: width,
                        child: _WornItem(entry: entry),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _WornItem extends StatelessWidget {
  const _WornItem({required this.entry});

  final ScheduledItem entry;

  @override
  Widget build(BuildContext context) {
    final gone = entry.clothingItemId == null;
    final String? status = entry.isDeleted
        ? 'Sudah dihapus dari lemari'
        : entry.isSwappedAway
        ? 'Pakaian tidak tersedia'
        : null;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: entry.isDeleted ? WdColors.cream : WdColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: WdColors.navyAlpha(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ColoredBox(
              color: WdColors.blush,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (!gone && entry.image.isNotEmpty)
                    WardrobeImage(
                      url: entry.image,
                      semanticLabel: entry.name,
                      opacity: entry.statusLabel.isNotEmpty ? 0.6 : 1,
                    ),
                  if (gone)
                    Center(
                      child: Text(
                        '×',
                        style: TextStyle(
                          fontSize: 30,
                          height: 36 / 30,
                          color: WdColors.slate.withValues(alpha: 0.5),
                        ),
                      ),
                    )
                  else if (entry.statusLabel.isNotEmpty)
                    Positioned(
                      left: 8,
                      top: 8,
                      right: 8,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: StatusBadge(entry.statusLabel),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w700,
                    color: entry.isDeleted ? WdColors.slate : WdColors.navy,
                    decoration: entry.isDeleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (status != null)
                  Text(
                    status,
                    style: WdText.small.copyWith(
                      fontWeight: FontWeight.w600,
                      color: WdColors.berry,
                    ),
                  )
                else
                  Text(
                    entry.sizeLabel.isEmpty
                        ? entry.categoryLabel
                        : '${entry.categoryLabel} · ${entry.sizeLabel}',
                    style: WdText.small,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// .cal-btn--outline / .cal-actions__delete
class _CalButton extends StatelessWidget {
  const _CalButton.outline({required this.label, required this.onTap})
    : danger = false;
  const _CalButton.danger({required this.label, required this.onTap})
    : danger = true;

  final String label;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: danger ? WdColors.berry : Colors.transparent,
      shape: StadiumBorder(
        side: danger
            ? BorderSide.none
            : BorderSide(color: WdColors.navyAlpha(0.25)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: WdText.button.copyWith(
                  fontWeight: danger ? FontWeight.w700 : FontWeight.w600,
                  color: danger ? WdColors.white : WdColors.navy,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pop-up "Hapus jadwal ini?" (.cal-dialog).
Future<bool> _confirmDelete(
  BuildContext context,
  OutfitSchedule schedule,
) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: WdColors.navyAlpha(0.4),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Material(
              color: context.sw.surface(WdColors.white),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Hapus jadwal ini?',
                      style: WdText.title.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Jadwal "${schedule.displayName}" pada '
                      '${formatLongDate(schedule.date)} akan dihapus. Outfit dan '
                      'pakaiannya tetap ada di Digital Wardrobe.',
                      style: WdText.body,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _DialogPill(
                          label: 'Batal',
                          onTap: () => Navigator.of(context).pop(false),
                        ),
                        const SizedBox(width: 8),
                        _DialogPill(
                          label: 'Ya, hapus',
                          danger: true,
                          onTap: () => Navigator.of(context).pop(true),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return result ?? false;
}

class _DialogPill extends StatelessWidget {
  const _DialogPill({
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: danger ? WdColors.berry : WdColors.white,
      shape: StadiumBorder(
        side: danger
            ? BorderSide.none
            : BorderSide(color: WdColors.navyAlpha(0.25)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: WdText.button.copyWith(
                  fontWeight: danger ? FontWeight.w700 : FontWeight.w600,
                  color: danger ? WdColors.white : WdColors.navy,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
