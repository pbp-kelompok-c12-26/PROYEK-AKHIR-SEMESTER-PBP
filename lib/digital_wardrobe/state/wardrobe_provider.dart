import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/wardrobe_api.dart';
import '../data/wardrobe_cache.dart';
import '../data/wardrobe_repository.dart';
import '../logic/wardrobe_logic.dart';
import '../models/choices.dart';
import '../models/clothing_item.dart';
import '../models/wardrobe_context.dart';

/// State halaman Lemari (pola Provider + ChangeNotifier).
///
/// Alur data: Widget -> method di sini -> [WardrobeRepository] -> API DRF.
/// Hasilnya disimpan di sini dan di [WardrobeCache], lalu [notifyListeners]
/// membuat widget yang mendengarkan (Consumer/context.watch) membangun ulang.
class WardrobeProvider extends ChangeNotifier {
  WardrobeProvider({
    required this.repository,
    WardrobeCache? cache,
    String Function()? ownerKey,
    this.searchDebounce = const Duration(milliseconds: 350),
  }) : _cache = cache ?? WardrobeCache(),
       _ownerKey = ownerKey ?? (() => '');

  final WardrobeRepository repository;
  final WardrobeCache _cache;
  final String Function() _ownerKey;

  /// Jeda pencarian; sama dengan `delay:350ms` HTMX di website.
  final Duration searchDebounce;

  /// Dipanggil saat sesi login habis (diatur oleh halaman, untuk kembali ke Login).
  VoidCallback? onSessionExpired;

  // ---------------- Data ----------------
  List<ClothingItem> _items = const [];
  List<Outfit> _outfits = const [];
  WardrobeContext _context = WardrobeContext.empty;

  List<ClothingItem> get items => _items;
  List<Outfit> get outfits => _outfits;
  WardrobeContext get wardrobeContext => _context;
  Set<int> get wardrobeIds => {for (final item in _items) item.id};

  // ---------------- Status muat ----------------
  bool _loading = false;
  bool _hasData = false;
  bool _offline = false;
  String? _error;
  DateTime? _cachedAt;
  bool _disposed = false;

  /// Sedang memuat dan belum ada data sama sekali (tampilkan loading penuh).
  bool get isInitialLoading => _loading && !_hasData;
  bool get isRefreshing => _loading && _hasData;
  bool get hasData => _hasData;

  /// Data tampil, tetapi status dari modul lain gagal dimuat sebagian.
  bool get hasPartialData => _hasData && !_loading && !_context.complete;

  /// Data yang tampil berasal dari cache karena server tidak terjangkau.
  bool get isOffline => _offline;
  String? get error => _error;
  DateTime? get cachedAt => _cachedAt;

  // ---------------- Tab & filter ----------------
  int _tab = 0; // 0 = Koleksi Pakaian, 1 = Koleksi Outfit
  WardrobeFilter _filter = const WardrobeFilter();
  Timer? _searchTimer;

  int get tab => _tab;
  WardrobeFilter get filter => _filter;

  List<ClothingItem> get filteredItems => filterItems(_items, _filter);
  List<ClothingItem> get visibleItems =>
      filteredItems.take(_filter.limit).toList();

  // ---------------- Mode pilih (hapus banyak) ----------------
  bool _selectMode = false;
  final Set<int> _selected = {};
  bool get selectMode => _selectMode;
  Set<int> get selected => Set.unmodifiable(_selected);

  // ---------------- Optimistic UI ----------------
  /// Data yang sedang dihapus dan menunggu jawaban server. Kartunya sudah
  /// langsung hilang dari daftar (optimistic UI); kalau server menolak, data
  /// dikembalikan ke posisi semula (rollback).
  /// Kunci: `item-<id>` / `outfit-<id>`.
  final Set<String> _removing = {};
  bool isRemoving(String key) => _removing.contains(key);

  // ======================================================================
  // MUAT DATA
  // ======================================================================

  /// Tampilkan cache dulu (kalau ada), lalu ambil data terbaru dari server.
  Future<void> load() async {
    final cached = await _cache.read(_ownerKey());
    if (cached != null && !_hasData) {
      _items = cached.items;
      _outfits = cached.outfits;
      _context = cached.context;
      _cachedAt = cached.savedAt;
      _hasData = true;
      _notify();
    }
    await refresh();
  }

  /// Ambil ulang semua data (pull-to-refresh, tombol "Coba lagi", setelah menyimpan).
  /// Sama dengan website yang memuat ulang halaman setelah tambah/edit/hapus.
  Future<void> refresh() async {
    if (_loading) {
      // Sudah ada yang memuat: muat sekali lagi setelah selesai supaya hasilnya terbaru.
      _refreshAgain = true;
      return;
    }
    _loading = true;
    _error = null;
    _notify();
    final version = _mutationVersion;
    try {
      final results = await Future.wait<Object>([
        repository.fetchItems(),
        repository.fetchOutfits(),
        repository.fetchContext(),
      ]);
      if (version != _mutationVersion) {
        // Ada perubahan (tambah/edit/hapus) selama memuat: hasil ini sudah basi.
        _refreshAgain = true;
        return;
      }
      _items = results[0] as List<ClothingItem>;
      _outfits = results[1] as List<Outfit>;
      _context = results[2] as WardrobeContext;
      _hasData = true;
      _offline = false;
      _cachedAt = null;
      _selected.retainAll(wardrobeIds);
      unawaited(_saveCache());
    } on SessionExpiredException {
      _handleSessionExpired();
    } on NetworkException catch (error) {
      _offline = _hasData;
      _error = error.message;
    } on ApiException catch (error) {
      _error = error.message;
    } catch (_) {
      _error = 'Gagal memuat lemari. Coba lagi.';
    } finally {
      _loading = false;
      _notify();
      if (_refreshAgain && !_disposed) {
        _refreshAgain = false;
        unawaited(refresh());
      }
    }
  }

  /// Naik setiap ada perubahan data lokal, untuk mendeteksi hasil refresh yang basi.
  int _mutationVersion = 0;
  bool _refreshAgain = false;

  Future<void> _saveCache() => _cache.write(
    _ownerKey(),
    items: _items,
    outfits: _outfits,
    context: _context,
  );

  /// Ambil 1 pakaian terbaru (halaman detail). null kalau sudah tidak ada di lemari.
  Future<ClothingItem?> reloadItem(int id) async {
    try {
      final item = await repository.fetchItem(id);
      _replaceItem(item);
      return item;
    } on ApiException catch (error) {
      if (error.status == 404) {
        // Sudah dihapus / sedang ditawarkan: hilang dari lemari (seperti redirect website).
        _items = _items.where((item) => item.id != id).toList();
        _notify();
        return null;
      }
      rethrow;
    } on SessionExpiredException {
      _handleSessionExpired();
      rethrow;
    }
  }

  // ======================================================================
  // TAB, FILTER, CARI, URUTKAN, MUAT LEBIH BANYAK
  // ======================================================================

  void setTab(int tab) {
    if (_tab == tab) return;
    _tab = tab;
    if (tab != 0) _exitSelectMode();
    _notify();
  }

  /// Mengubah filter mengembalikan jumlah kartu ke 12 (form filter website tidak
  /// membawa parameter `limit`).
  void setShow(String show) => _setFilter(_filter.copyWith(show: show));
  void setCategory(String category) =>
      _setFilter(_filter.copyWith(category: category));
  void setSort(String sort) => _setFilter(_filter.copyWith(sort: sort));

  /// Pencarian dengan debounce: filter baru dijalankan 350 ms setelah berhenti mengetik.
  void setQueryDebounced(String query) {
    _searchTimer?.cancel();
    _searchTimer = Timer(searchDebounce, () => setQuery(query));
  }

  void setQuery(String query) {
    _searchTimer?.cancel();
    if (query == _filter.query) return;
    _setFilter(_filter.copyWith(query: query));
  }

  /// Tombol "Hapus filter" (link ?tab=pakaian): semua filter kembali ke awal.
  void clearFilters() {
    _searchTimer?.cancel();
    _setFilter(const WardrobeFilter());
  }

  void loadMore() {
    _filter = _filter.copyWith(limit: _filter.limit + WardrobeChoices.pageSize);
    _notify();
  }

  void _setFilter(WardrobeFilter next) {
    _filter = next.copyWith(limit: WardrobeChoices.pageSize);
    // Pakaian yang tidak lagi tampil ikut dilepas dari pilihan.
    final shown = {for (final item in visibleItems) item.id};
    _selected.retainAll(shown);
    _notify();
  }

  // ======================================================================
  // MODE PILIH & HAPUS BANYAK (bulk-delete.js + views.item_bulk_delete)
  // ======================================================================

  bool isLocked(int itemId) => _context.lockedItemIds.contains(itemId);

  void toggleSelectMode() {
    if (_selectMode) {
      _exitSelectMode();
    } else {
      _selectMode = true;
    }
    _notify();
  }

  void _exitSelectMode() {
    _selectMode = false;
    _selected.clear();
  }

  void toggleSelected(int itemId) {
    if (isLocked(itemId)) return; // checkbox disabled untuk pakaian terkunci
    if (!_selected.remove(itemId)) _selected.add(itemId);
    _notify();
  }

  /// Pakaian tampil yang boleh dipilih (tidak terkunci swap request).
  List<int> get selectableVisibleIds => [
    for (final item in visibleItems)
      if (!isLocked(item.id)) item.id,
  ];

  bool get allVisibleSelected {
    final ids = selectableVisibleIds;
    return ids.isNotEmpty && ids.every(_selected.contains);
  }

  /// "Pilih semua" / "Batalkan pilihan".
  void toggleSelectAll() {
    if (allVisibleSelected) {
      _selected.clear();
    } else {
      _selected.addAll(selectableVisibleIds);
    }
    _notify();
  }

  /// Hapus pakaian terpilih. Kartu langsung memudar (optimistic), lalu yang
  /// benar-benar dihapus server hilang; yang dilewati kembali normal.
  Future<String> deleteSelected() async {
    final ids = _selected.toList();
    final invalid = validateBulkSelection(ids.length);
    if (invalid.isNotEmpty) throw ApiException(400, invalid);

    // Optimistic: semua kartu terpilih langsung hilang dari grid.
    final idSet = ids.toSet();
    final taken = <(int, ClothingItem)>[
      for (var i = 0; i < _items.length; i++)
        if (idSet.contains(_items[i].id)) (i, _items[i]),
    ];
    _mutationVersion++;
    _items = _items.where((item) => !idSet.contains(item.id)).toList();
    _removing.addAll(ids.map((id) => 'item-$id'));
    _notify();
    try {
      final result = await repository.bulkDelete(ids);
      final removed = result.removed.toSet();
      _mutationVersion++;
      // Yang dilewati server (mis. terkunci swap request) dikembalikan.
      final skipped = [
        for (final entry in taken)
          if (!removed.contains(entry.$2.id)) entry,
      ];
      _items = _restore(_items, skipped, (item) => item.id);
      _selected.removeAll(removed);
      if (_selected.isEmpty) _exitSelectMode();
      unawaited(refresh());
      return result.message;
    } catch (error) {
      _mutationVersion++;
      _items = _restore(_items, taken, (item) => item.id);
      if (error is SessionExpiredException) {
        _handleSessionExpired();
      } else {
        unawaited(refresh());
      }
      rethrow;
    } finally {
      _removing.removeAll(ids.map((id) => 'item-$id'));
      _notify();
    }
  }

  // ======================================================================
  // PAKAIAN: TAMBAH / EDIT / HAPUS
  // ======================================================================

  /// Simpan pakaian (POST baru / PATCH edit). Mengembalikan pesan sukses website.
  Future<String> saveItem({
    ClothingItem? existing,
    required Map<String, String> fields,
    UploadFile? image,
  }) async {
    try {
      final saved = await repository.saveItem(
        id: existing?.id,
        fields: fields,
        image: image,
      );
      _mutationVersion++;
      if (existing == null) {
        _items = [saved, ..._items];
      } else {
        _replaceItem(saved);
      }
      _notify();
      unawaited(refresh()); // outfit yang memakai pakaian ini ikut diperbarui
      return existing == null
          ? '"${saved.name}" masuk ke lemarimu.'
          : 'Perubahan tersimpan.';
    } on SessionExpiredException {
      _handleSessionExpired();
      rethrow;
    }
  }

  /// Hapus satu pakaian dengan optimistic UI. Mengembalikan pesan sukses.
  Future<String> deleteItem(ClothingItem item) async {
    if (item.isListedForSwap) {
      throw ApiException(
        409,
        listedMessageTemplate.replaceAll('{name}', item.name),
      );
    }
    if (isLocked(item.id)) {
      throw ApiException(409, lockedDeleteMessage(item.name));
    }

    // ClothingItem.is_in_use(): di outfit / Kalender Outfit -> diarsipkan.
    final archived =
        outfitsUsingItem(item.id, _outfits).isNotEmpty ||
        _context.scheduledItemIds.contains(item.id);
    final key = 'item-${item.id}';
    // Optimistic: kartu langsung hilang sebelum server menjawab.
    final index = _items.indexWhere((other) => other.id == item.id);
    final taken = index < 0
        ? <(int, ClothingItem)>[]
        : <(int, ClothingItem)>[(index, _items[index])];
    _mutationVersion++;
    _items = _items.where((other) => other.id != item.id).toList();
    _selected.remove(item.id);
    _removing.add(key);
    _notify();
    try {
      await repository.deleteItem(item.id);
      _mutationVersion++;
      unawaited(refresh());
      return itemDeletedMessage(item.name, archived: archived);
    } catch (error) {
      // Rollback: server menolak / offline, pakaian kembali ke posisinya.
      _mutationVersion++;
      _items = _restore(_items, taken, (other) => other.id);
      if (error is SessionExpiredException) {
        _handleSessionExpired();
      } else {
        unawaited(refresh());
      }
      rethrow;
    } finally {
      _removing.remove(key);
      _notify();
    }
  }

  // ======================================================================
  // OUTFIT: TAMBAH / EDIT / HAPUS
  // ======================================================================

  Future<String> saveOutfit({
    Outfit? existing,
    required String name,
    required String description,
    required List<int> itemIds,
  }) async {
    try {
      final saved = await repository.saveOutfit(
        id: existing?.id,
        name: name,
        description: description,
        itemIds: itemIds,
      );
      _mutationVersion++;
      if (existing == null) {
        _outfits = [saved, ..._outfits];
      } else {
        _outfits = [
          for (final outfit in _outfits) outfit.id == saved.id ? saved : outfit,
        ];
      }
      _notify();
      unawaited(refresh());
      return existing == null
          ? 'Outfit "${saved.name}" tersimpan.'
          : 'Perubahan outfit tersimpan.';
    } on SessionExpiredException {
      _handleSessionExpired();
      rethrow;
    }
  }

  Future<String> deleteOutfit(Outfit outfit) async {
    final upcoming = _context.scheduleOf(outfit.id).upcoming;
    final key = 'outfit-${outfit.id}';
    // Optimistic: kartu outfit langsung hilang sebelum server menjawab.
    final index = _outfits.indexWhere((other) => other.id == outfit.id);
    final taken = index < 0
        ? <(int, Outfit)>[]
        : <(int, Outfit)>[(index, _outfits[index])];
    _mutationVersion++;
    _outfits = _outfits.where((other) => other.id != outfit.id).toList();
    _removing.add(key);
    _notify();
    try {
      await repository.deleteOutfit(outfit.id);
      _mutationVersion++;
      unawaited(refresh());
      return outfitDeletedMessage(outfit.name, upcomingRemoved: upcoming);
    } catch (error) {
      // Rollback: outfit kembali ke posisinya kalau server menolak / offline.
      _mutationVersion++;
      _outfits = _restore(_outfits, taken, (other) => other.id);
      if (error is SessionExpiredException) {
        _handleSessionExpired();
      } else {
        unawaited(refresh());
      }
      rethrow;
    } finally {
      _removing.remove(key);
      _notify();
    }
  }

  // ======================================================================
  // BANTUAN
  // ======================================================================

  ClothingItem? itemById(int id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  Outfit? outfitById(int id) {
    for (final outfit in _outfits) {
      if (outfit.id == id) return outfit;
    }
    return null;
  }

  OutfitSummary summaryOf(Outfit outfit) =>
      summarizeOutfit(outfit, wardrobeIds: wardrobeIds, context: _context);

  String statusOf(int itemId) =>
      itemStatusLabel(itemId, wardrobeIds: wardrobeIds, context: _context);

  void _replaceItem(ClothingItem updated) {
    if (_items.any((item) => item.id == updated.id)) {
      _items = [
        for (final item in _items) item.id == updated.id ? updated : item,
      ];
    } else {
      // Detail dibuka sebelum lemari selesai dimuat: tambahkan supaya tampil.
      _items = [updated, ..._items];
    }
    _notify();
  }

  /// Kembalikan data yang gagal dihapus ke posisi semula (rollback).
  /// [removed] berisi (index lama, data), urut dari index terkecil.
  static List<T> _restore<T>(
    List<T> current,
    List<(int, T)> removed,
    int Function(T) idOf,
  ) {
    final result = [...current];
    for (final (index, value) in removed) {
      if (result.any((other) => idOf(other) == idOf(value))) continue;
      result.insert(index.clamp(0, result.length), value);
    }
    return result;
  }

  void _handleSessionExpired() {
    unawaited(_cache.clear());
    onSessionExpired?.call();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
