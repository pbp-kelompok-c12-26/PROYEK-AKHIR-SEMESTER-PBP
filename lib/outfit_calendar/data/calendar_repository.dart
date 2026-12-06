import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../models/outfit_schedule.dart';

/// Semua request modul Outfit Calendar ke API DRF.
///
/// Memakai ulang [WardrobeApi] (modul Digital Wardrobe) karena kelas itu sudah
/// mengurus cookie sesi login, token CSRF, serta method PATCH dan DELETE yang
/// tidak tersedia di `CookieRequest`.
class CalendarRepository {
  CalendarRepository(CookieRequest request) : _api = WardrobeApi(request);

  /// Untuk test: pakai [WardrobeApi] yang sudah ada.
  CalendarRepository.withApi(this._api);

  final WardrobeApi _api;

  static const _schedulesPath = '/api/outfit-calendar/schedules/';
  static const _outfitsPath = '/api/digital-wardrobe/outfits/';

  /// GET semua jadwal milik user yang sedang login, urut dari tanggal terlama.
  Future<List<OutfitSchedule>> fetchSchedules() async {
    final data = await _api.get(_schedulesPath);
    final List<dynamic> rows = data is List ? data : [];
    final schedules = rows
        .map((row) => OutfitSchedule.fromJson(row as Map<String, dynamic>))
        .toList();
    schedules.sort((a, b) => a.date.compareTo(b.date));
    return schedules;
  }

  /// GET satu jadwal (halaman detail jadwal).
  Future<OutfitSchedule> fetchSchedule(int id) async {
    final data = await _api.get('$_schedulesPath$id/');
    return OutfitSchedule.fromJson(data as Map<String, dynamic>);
  }

  /// GET daftar outfit milik user untuk dipilih di form, urut nama
  /// (OutfitScheduleForm: `order_by('name')`).
  Future<List<OutfitOption>> fetchOutfits() async {
    final data = await _api.get(_outfitsPath);
    final List<dynamic> rows = data is List ? data : [];
    return rows
        .map((row) => OutfitOption.fromJson(row as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  /// POST jadwal baru. Server membalas 201 + data jadwal yang dibuat.
  Future<OutfitSchedule> create({
    required DateTime date,
    required int outfitId,
    required String note,
  }) async {
    final data = await _api.sendJson('POST', _schedulesPath, {
      'date': toApiDate(date),
      'outfit_id': outfitId,
      'note': note,
    });
    return OutfitSchedule.fromJson(data as Map<String, dynamic>);
  }

  /// PATCH jadwal yang sudah ada.
  Future<OutfitSchedule> update(
    int id, {
    required DateTime date,
    required int outfitId,
    required String note,
  }) async {
    final data = await _api.sendJson('PATCH', '$_schedulesPath$id/', {
      'date': toApiDate(date),
      'outfit_id': outfitId,
      'note': note,
    });
    return OutfitSchedule.fromJson(data as Map<String, dynamic>);
  }

  /// DELETE jadwal. Server membalas 204 tanpa isi.
  Future<void> delete(int id) async {
    await _api.delete('$_schedulesPath$id/');
  }
}
