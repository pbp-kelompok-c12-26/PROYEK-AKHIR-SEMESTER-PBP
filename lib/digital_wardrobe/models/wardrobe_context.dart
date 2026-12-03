/// Data pendukung yang di website dihitung langsung oleh views.py, tetapi tidak
/// ada di serializer API Digital Wardrobe. Di aplikasi, data ini disusun dari
/// endpoint baca modul lain (lihat WardrobeRepository.fetchContext):
///
/// - [lockedItemIds]   : pakaian yang dipakai swap request Pending/Awaiting
///                       (views.index -> annotate swap_request_locked).
/// - [listedItemIds]   : pakaian yang sedang ditawarkan di Items for Swap
///                       (ClothingItem.is_listed_for_swap; tidak ada di daftar lemari).
/// - [swappedAwayIds]  : pakaian yang sudah berpindah pemilik lewat swap selesai
///                       (ClothingItem.is_swapped_away -> "Pakaian tidak tersedia").
/// - [schedules]       : jumlah jadwal mendatang & riwayat per outfit di Kalender Outfit
///                       (views.schedule_counts, untuk peringatan di dialog hapus outfit).
/// - [scheduledItemIds]: pakaian yang tercatat di Kalender Outfit (bagian dari
///                       ClothingItem.is_in_use(): menentukan pesan "diarsipkan" saat dihapus).
class WardrobeContext {
  const WardrobeContext({
    this.lockedItemIds = const {},
    this.listedItemIds = const {},
    this.swappedAwayIds = const {},
    this.schedules = const {},
    this.scheduledItemIds = const {},
    this.complete = true,
  });

  static const empty = WardrobeContext(complete: false);

  final Set<int> lockedItemIds;
  final Set<int> listedItemIds;
  final Set<int> swappedAwayIds;
  final Map<int, ScheduleCount> schedules;
  final Set<int> scheduledItemIds;

  /// false kalau salah satu endpoint modul lain gagal dimuat (data bisa kurang lengkap).
  final bool complete;

  /// Jumlah pakaian yang tersedia untuk swap (stat "Tersedia untuk swap").
  int get totalForSwap => listedItemIds.length;

  ScheduleCount scheduleOf(int outfitId) =>
      schedules[outfitId] ?? const ScheduleCount(0, 0);

  factory WardrobeContext.fromJson(Map<String, dynamic> json) {
    Set<int> ids(String key) => (json[key] as List<dynamic>? ?? const [])
        .map((value) => int.tryParse('$value') ?? 0)
        .toSet();
    final schedules = <int, ScheduleCount>{};
    final raw = json['schedules'];
    if (raw is Map) {
      raw.forEach((key, value) {
        if (value is List && value.length == 2) {
          schedules[int.tryParse('$key') ?? 0] = ScheduleCount(
            int.tryParse('${value[0]}') ?? 0,
            int.tryParse('${value[1]}') ?? 0,
          );
        }
      });
    }
    return WardrobeContext(
      lockedItemIds: ids('locked'),
      listedItemIds: ids('listed'),
      swappedAwayIds: ids('swapped_away'),
      schedules: schedules,
      scheduledItemIds: ids('scheduled_items'),
      complete: json['complete'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'locked': lockedItemIds.toList(),
    'listed': listedItemIds.toList(),
    'swapped_away': swappedAwayIds.toList(),
    'schedules': schedules.map(
      (key, value) => MapEntry('$key', [value.upcoming, value.history]),
    ),
    'scheduled_items': scheduledItemIds.toList(),
    'complete': complete,
  };
}

/// (jadwal mendatang, riwayat) satu outfit di Kalender Outfit.
class ScheduleCount {
  const ScheduleCount(this.upcoming, this.history);

  final int upcoming;
  final int history;
}
