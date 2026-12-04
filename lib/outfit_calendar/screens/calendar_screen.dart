import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../screens/wardrobe_screen.dart';
import '../data/calendar_repository.dart';
import '../models/outfit_schedule.dart';
import '../session.dart';
import '../widgets/calendar_hero.dart';
import '../widgets/month_calendar.dart';
import '../widgets/schedule_card.dart';
import 'schedule_form_screen.dart';

/// Halaman utama modul Outfit Calendar (tab "Kalender").
///
/// Tampilannya mengikuti `outfit_calendar/index.html` di website: banner
/// hologram, kalender bulanan, dan kotak "Jadwal Mendatang". Semua data
/// diambil dari API DRF Django.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

/// Data satu halaman: jadwal + outfit (untuk foto kolase dan cek "belum punya
/// outfit").
class _CalendarData {
  const _CalendarData(this.schedules, this.outfits);

  final List<OutfitSchedule> schedules;
  final List<OutfitOption> outfits;
}

/// Teks tanpa `fontFamily` mewarisi font dari Scaffold AppShell (Roboto),
/// jadi semua teks modul ini dipaksa memakai Poppins seperti website.
const _poppins = TextStyle(fontFamily: 'Poppins');

class _CalendarScreenState extends State<CalendarScreen> {
  late final CalendarRepository _repo;
  late Future<_CalendarData> _future;
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    _repo = CalendarRepository(context.read<CookieRequest>());
    final today = DateTime.now();
    _month = DateTime(today.year, today.month);
    // Future dibuat sekali di initState, bukan di build(), supaya API tidak
    // dipanggil ulang setiap kali layar di-rebuild.
    _future = _load();
  }

  Future<_CalendarData> _load() async {
    try {
      final schedules = await _repo.fetchSchedules();
      final outfits = await _repo.fetchOutfits();
      return _CalendarData(schedules, outfits);
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
      rethrow;
    }
  }

  Future<void> _reload() async {
    final future = _load();
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {
      // Error sudah ditampilkan oleh FutureBuilder.
    }
  }

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  void _goToToday() {
    final today = DateTime.now();
    setState(() => _month = DateTime(today.year, today.month));
  }

  Future<void> _openForm({OutfitSchedule? existing, DateTime? date}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            ScheduleFormScreen(existing: existing, initialDate: date),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Jadwal outfit berhasil dibuat.'
                : 'Jadwal outfit berhasil diperbarui.',
          ),
        ),
      );
      await _reload();
    }
  }

  Future<void> _openWardrobe() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Lemari Digital')),
          body: const WardrobeScreen(),
        ),
      ),
    );
    if (mounted) await _reload();
  }

  Future<void> _confirmDelete(OutfitSchedule schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => WardrobeTheme(
        child: AlertDialog(
          title: const Text('Hapus jadwal?'),
          content: Text(
            'Jadwal "${schedule.displayName}" pada '
            '${formatLongDate(schedule.date)} akan dihapus.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: WdColors.berry),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await _repo.delete(schedule.id);
      messenger.showSnackBar(
        const SnackBar(content: Text('Jadwal outfit dihapus.')),
      );
      await _reload();
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(error))));
    }
  }

  void _openDetail(OutfitSchedule schedule) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: WdColors.white,
      builder: (sheetContext) => WardrobeTheme(
        child: DefaultTextStyle.merge(
          style: _poppins,
          child: _ScheduleDetailSheet(
            schedule: schedule,
            onEdit: () {
              Navigator.pop(sheetContext);
              _openForm(existing: schedule);
            },
            onDelete: () {
              Navigator.pop(sheetContext);
              _confirmDelete(schedule);
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WardrobeTheme(
      child: DefaultTextStyle.merge(
        style: _poppins,
        child: ColoredBox(
          color: WdColors.cream,
          child: FutureBuilder<_CalendarData>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: WdColors.berry),
                );
              }
              if (snapshot.hasError) {
                return _ErrorView(
                  message: friendlyError(snapshot.error),
                  onRetry: _reload,
                );
              }
              return _buildPage(snapshot.data!);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPage(_CalendarData data) {
    final byDate = {
      for (final schedule in data.schedules) toApiDate(schedule.date): schedule,
    };
    final today = DateUtils.dateOnly(DateTime.now());
    // Sama dengan views.py: 5 jadwal terdekat mulai hari ini.
    final upcoming = data.schedules
        .where((schedule) => !schedule.date.isBefore(today))
        .take(5)
        .toList();

    // id pakaian -> URL foto, dari semua outfit milik user.
    final imageById = <int, String>{
      for (final outfit in data.outfits) ...outfit.itemImages,
    };
    List<String> thumbsFor(OutfitSchedule schedule) => [
      for (final item in schedule.items)
        if (item.clothingItemId != null &&
            imageById[item.clothingItemId] != null)
          imageById[item.clothingItemId]!,
    ].take(4).toList();

    final calendar = MonthCalendar(
      month: _month,
      schedulesByDate: byDate,
      thumbsFor: thumbsFor,
      onPrev: () => _changeMonth(-1),
      onNext: () => _changeMonth(1),
      onToday: _goToToday,
      onTapSchedule: _openDetail,
      onTapEmpty: (date) => _openForm(date: date),
    );
    final upcomingCard = UpcomingSchedulesCard(
      schedules: upcoming,
      onTap: _openDetail,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal = width >= WdBreakpoints.sm ? 24.0 : 16.0;
        final wide = width >= WdBreakpoints.lg;

        return RefreshIndicator(
          color: WdColors.berry,
          onRefresh: _reload,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 40),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1216),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CalendarHero(
                        onAdd: () => _openForm(date: DateTime.now()),
                      ),
                      if (data.outfits.isEmpty) ...[
                        const SizedBox(height: 24),
                        _NoOutfitCard(onCreate: _openWardrobe),
                      ],
                      const SizedBox(height: 24),
                      // .cal-layout: kalender + kotak 300 px di layar lebar
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: calendar),
                            const SizedBox(width: 24),
                            SizedBox(width: 300, child: upcomingCard),
                          ],
                        )
                      else ...[
                        calendar,
                        const SizedBox(height: 24),
                        upcomingCard,
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// .cal-no-outfit: muncul kalau user belum punya outfit sama sekali.
class _NoOutfitCard extends StatelessWidget {
  const _NoOutfitCard({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    const text = Text(
      'Kamu belum punya outfit. Buat outfit dulu di Digital Wardrobe supaya '
      'bisa dijadwalkan.',
      style: TextStyle(fontSize: 14, height: 20 / 14, color: WdColors.navy),
    );
    final button = FilledButton(
      onPressed: onCreate,
      style: FilledButton.styleFrom(
        backgroundColor: WdColors.berry,
        foregroundColor: WdColors.white,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: const Text('Buat outfit'),
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: WdColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: WdColors.navyAlpha(0.1)),
      ),
      child: sm
          ? Row(
              children: [
                const Expanded(child: text),
                const SizedBox(width: 12),
                button,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [text, const SizedBox(height: 12), button],
            ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: WdColors.navyAlpha(0.4),
            ),
            const SizedBox(height: 12),
            const Text('Kalender belum bisa dimuat', style: WdText.title),
            const SizedBox(height: 4),
            Text(message, textAlign: TextAlign.center, style: WdText.body),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Detail satu jadwal (bottom sheet): outfit, pakaian yang dipakai, catatan.
class _ScheduleDetailSheet extends StatelessWidget {
  const _ScheduleDetailSheet({
    required this.schedule,
    required this.onEdit,
    required this.onDelete,
  });

  final OutfitSchedule schedule;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    const sectionTitle = TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w800,
      color: WdColors.navy,
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formatLongDate(schedule.date),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: WdColors.plum,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              schedule.displayName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: WdColors.navy,
              ),
            ),
            if (schedule.outfitDeleted)
              const Text(
                'Outfit ini sudah dihapus dari lemari.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: WdColors.slate,
                ),
              ),
            const SizedBox(height: 16),
            const Text('Pakaian yang dipakai', style: sectionTitle),
            const SizedBox(height: 6),
            if (schedule.items.isEmpty)
              const Text('-', style: WdText.body)
            else
              for (final item in schedule.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    item.isDeleted
                        ? '• ${item.name} (sudah dihapus dari lemari)'
                        : '• ${item.name}',
                    style: WdText.body.copyWith(
                      color: item.isDeleted ? WdColors.slate : WdColors.navy,
                    ),
                  ),
                ),
            const SizedBox(height: 16),
            const Text('Catatan', style: sectionTitle),
            const SizedBox(height: 6),
            Text(
              schedule.note.isEmpty ? '-' : schedule.note,
              style: WdText.body,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: WdColors.berry,
                      side: BorderSide(
                        color: WdColors.berry.withValues(alpha: 0.4),
                      ),
                      shape: const StadiumBorder(),
                      minimumSize: const Size(0, 44),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Ubah'),
                    style: FilledButton.styleFrom(
                      backgroundColor: WdColors.btnNavy,
                      shape: const StadiumBorder(),
                      minimumSize: const Size(0, 44),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
