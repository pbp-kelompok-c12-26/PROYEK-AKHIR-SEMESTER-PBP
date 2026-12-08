import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../data/calendar_repository.dart';
import '../models/outfit_schedule.dart';
import '../session.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../widgets/app_nav.dart';
import '../calendar_routes.dart';
import '../widgets/calendar_hero.dart';
import '../widgets/month_calendar.dart';
import '../widgets/schedule_card.dart';
import '../../theme/pink_theme.dart';
import '../../widgets/site_footer.dart';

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

  void _showMonthOf(DateTime date) {
    setState(() => _month = DateTime(date.year, date.month));
  }

  /// Form tambah jadwal. Setelah tersimpan: pesan sukses lalu buka bulan
  /// jadwal itu (redirect `_month_url(schedule.date)` di views.py).
  Future<void> _openForm({DateTime? date}) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final saved = await openScheduleForm(context, date: date);
    if (saved == null || !mounted) return;
    showWardrobeToastOn(
      messenger,
      'Outfit "${saved.displayName}" dijadwalkan untuk ${formatDate(saved.date)}.',
    );
    _showMonthOf(saved.date);
    await _reload();
  }

  /// Halaman detail jadwal; kalau jadwal dihapus, kalender membuka bulan
  /// tanggal tersebut dan menampilkan pesan seperti website.
  Future<void> _openDetail(OutfitSchedule schedule) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final deletedDate = await openScheduleDetail(context, schedule.id);
    if (!mounted) return;
    if (deletedDate != null) {
      showWardrobeToastOn(
        messenger,
        'Jadwal ${formatDate(deletedDate)} dihapus.',
      );
      _showMonthOf(deletedDate);
    }
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return WardrobeTheme(
      child: DefaultTextStyle.merge(
        style: _poppins,
        child: ColoredBox(
          // Transparan di tema pink supaya gradasi halaman terlihat.
          color: context.sw.page(WdColors.cream),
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

    final calendar = MonthCalendar(
      month: _month,
      schedulesByDate: byDate,
      thumbsFor: (schedule) => schedule.thumbs,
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
            padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 0),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1216),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CalendarHero(onAdd: _openForm),
                      if (data.outfits.isEmpty) ...[
                        const SizedBox(height: 24),
                        const _NoOutfitCard(onCreate: AppNav.openAddOutfit),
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
              const SiteFooter(sidePadding: false),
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
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.1))),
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
