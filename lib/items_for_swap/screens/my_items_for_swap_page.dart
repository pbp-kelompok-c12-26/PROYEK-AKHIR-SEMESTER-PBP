import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../models/item_for_swap.dart';
import '../repositories/items_for_swap_repository.dart';
import 'add_item_for_swap_page.dart';
import 'edit_item_for_swap_page.dart';

class MyItemsForSwapPage extends StatefulWidget {
  final CookieRequest request;

  const MyItemsForSwapPage({super.key, required this.request});

  @override
  State<MyItemsForSwapPage> createState() => _MyItemsForSwapPageState();
}

class _MyItemsForSwapPageState extends State<MyItemsForSwapPage>
    with SingleTickerProviderStateMixin {
  static const Color primary = Color(0xFF191F63);
  static const Color background = Color(0xFFF7F5F1);
  
  static const Color darkText = Color(0xFF29263D);
  static const Color borderColor = Color(0xFFE9DFE8);

  late final ItemsForSwapRepository repository;
  late final TabController tabController;

  final TextEditingController searchController = TextEditingController();

  List<ItemForSwap> listings = [];
  bool isLoading = true;
  String? errorMessage;
  String sortBy = 'Terbaru';

  @override
  void initState() {
    super.initState();

    repository = ItemsForSwapRepository(WardrobeApi(widget.request));
    tabController = TabController(length: 2, vsync: this);
    fetchListings();
  }

  @override
  void dispose() {
    tabController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> fetchListings() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await repository.fetchMyListings();

      if (!mounted) return;

      setState(() {
        listings = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> openAddPage() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddItemForSwapPage(request: widget.request),
      ),
    );

    if (result == true && mounted) {
      await fetchListings();
    }
  }

  Future<void> openEditPage(ItemForSwap item) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EditItemForSwapPage(request: widget.request, item: item),
      ),
    );

    if (result == true && mounted) {
      await fetchListings();
    }
  }

  List<ItemForSwap> get activeListings =>
      listings.where((item) => item.status == 'available').toList();

  List<ItemForSwap> get completedListings =>
      listings.where((item) => item.status == 'swapped').toList();

  List<ItemForSwap> filteredItems(List<ItemForSwap> source) {
    final keyword = searchController.text.trim().toLowerCase();

    final result = source.where((item) {
      return item.clothingItem.name.toLowerCase().contains(keyword) ||
          item.clothingItem.categoryLabel.toLowerCase().contains(keyword) ||
          item.meetingLocation.toLowerCase().contains(keyword);
    }).toList();

    if (sortBy == 'Terlama') {
      result.sort((a, b) {
        return (a.postedAt ?? DateTime(2000)).compareTo(
          b.postedAt ?? DateTime(2000),
        );
      });
    } else if (sortBy == 'Nama A-Z') {
      result.sort(
        (a, b) => a.clothingItem.name.compareTo(b.clothingItem.name),
      );
    } else {
      result.sort((a, b) {
        return (b.postedAt ?? DateTime(2000)).compareTo(
          a.postedAt ?? DateTime(2000),
        );
      });
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: Column(
        children: [
          _buildHeader(),
          _buildTabs(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFD66F9A),
            Color(0xFFC36FAD),
            Color(0xFFA69AE8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.checkroom,
                  color: Colors.white,
                  size: 28,
                ),
                SizedBox(width: 10),
                Text(
                  'Item untuk Swap',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Kelola pakaian yang ingin kamu tukarkan.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildHeaderStat(
                  'Item Aktif',
                  activeListings.length.toString(),
                  Icons.swap_horiz,
                ),
                const SizedBox(width: 12),
                _buildHeaderStat(
                  'Swap Selesai',
                  completedListings.length.toString(),
                  Icons.check_circle_outline,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderStat(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.17),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 25),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // TABS
  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EAF0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: TabBar(
        controller: tabController,
        indicator: BoxDecoration(
          color: primary,
          borderRadius: BorderRadius.circular(11),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: primary,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
        tabs: const [
          Tab(text: 'Item Swap Aktif'),
          Tab(text: 'Swap Selesai'),
        ],
      ),
    );
  }

  // BODY
  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: primary),
      );
    }

    if (errorMessage != null) {
      return _buildError();
    }

    return TabBarView(
      controller: tabController,
      children: [
        _buildListingTab(activeListings, true),
        _buildListingTab(completedListings, false),
      ],
    );
  }

  Widget _buildListingTab(
    List<ItemForSwap> items,
    bool isActiveTab,
  ) {
    final filtered = filteredItems(items);

    return RefreshIndicator(
      color: primary,
      onRefresh: fetchListings,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 25),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (isActiveTab) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: openAddPage,
                icon: const Icon(Icons.add),
                label: const Text(
                  'Tambah Item Swap',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],
          _buildSearchAndSort(),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daftar Pakaian',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: darkText,
                ),
              ),
              Text(
                '${filtered.length} item',
                style: const TextStyle(
                  color: primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            _buildEmptyState(isActiveTab)
          else
            ...filtered.map(_buildItemCard),
        ],
      ),
    );
  }

  // SEARCH AND SORT
  Widget _buildSearchAndSort() {
    return Column(
      children: [
        TextField(
          controller: searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Cari nama pakaian, kategori, lokasi...',
            prefixIcon: const Icon(Icons.search, color: primary),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: primary,
                width: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(Icons.sort, color: primary, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Urutkan:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: sortBy,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: borderColor),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Terbaru',
                    child: Text('Terbaru'),
                  ),
                  DropdownMenuItem(
                    value: 'Terlama',
                    child: Text('Terlama'),
                  ),
                  DropdownMenuItem(
                    value: 'Nama A-Z',
                    child: Text('Nama A-Z'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => sortBy = value);
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ITEM CARD
  Widget _buildItemCard(ItemForSwap item) {
    final clothing = item.clothingItem;
    final isAvailable = item.status == 'available';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                child: clothing.image.isNotEmpty
                    ? Image.network(
                        clothing.image,
                        height: 190,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _imagePlaceholder(),
                      )
                    : _imagePlaceholder(),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: _buildStatus(isAvailable),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  clothing.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '${clothing.categoryLabel}  •  ${clothing.sizeLabel}',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.meetingLocation.isEmpty
                            ? 'Lokasi belum diisi'
                            : item.meetingLocation,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.people_outline,
                      size: 18,
                      color: primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${item.requestCount} permintaan',
                      style: const TextStyle(fontSize: 13),
                    ),
                    const Spacer(),
                    if (item.postedAt != null)
                      Text(
                        _formatDate(item.postedAt!),
                        style: const TextStyle(
                          color: Colors.black45,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showItemDetails(item),
                        icon: const Icon(
                          Icons.visibility_outlined,
                          size: 17,
                        ),
                        label: const Text('Detail'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primary,
                          side: const BorderSide(color: primary),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    if (isAvailable) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => openEditPage(item),
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 17,
                          ),
                          label: const Text('Edit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // STATUS
  Widget _buildStatus(bool available) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: available
            ? const Color(0xFFE5F5EA)
            : const Color(0xFFFFEEDC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        available ? 'Tersedia' : 'Sudah Ditukar',
        style: TextStyle(
          color: available
              ? const Color(0xFF247443)
              : Colors.deepOrange,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  // IMAGE PLACEHOLDER
  Widget _imagePlaceholder() {
    return Container(
      height: 190,
      width: double.infinity,
      color: const Color(0xFFF1EAF0),
      child: const Center(
        child: Icon(
          Icons.checkroom_outlined,
          size: 55,
          color: primary,
        ),
      ),
    );
  }

  // EMPTY STATE
  Widget _buildEmptyState(bool active) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFFF6EAF0),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.checkroom_outlined,
              size: 43,
              color: primary,
            ),
          ),
          const SizedBox(height: 17),
          Text(
            active
                ? 'Belum Ada Item Swap Aktif'
                : 'Belum Ada Swap Selesai',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            active
                ? 'Tambahkan pakaian dari Digital Wardrobe untuk mulai bertukar.'
                : 'Pakaian yang sudah berhasil ditukar akan muncul di sini.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),
          if (active) ...[
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: openAddPage,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Item Swap'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // DETAIL BOTTOM SHEET
  void _showItemDetails(ItemForSwap item) {
    final clothing = item.clothingItem;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Detail Item Swap',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),
                const SizedBox(height: 16),
                if (clothing.image.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      clothing.image,
                      height: 190,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _imagePlaceholder(),
                    ),
                  )
                else
                  _imagePlaceholder(),
                const SizedBox(height: 16),
                Text(
                  clothing.name,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 12),
                _detailRow('Kategori', clothing.categoryLabel),
                _detailRow('Ukuran', clothing.sizeLabel),
                _detailRow('Kondisi', clothing.condition),
                _detailRow('Warna', clothing.color),
                _detailRow('Lokasi', item.meetingLocation),
                _detailRow('Tempat bertemu', item.meetingPlace),
                _detailRow('Alasan/deskripsi', item.reason),
                _detailRow(
                  'Jumlah permintaan',
                  '${item.requestCount}',
                ),
                _detailRow(
                  'Status',
                  item.status == 'available'
                      ? 'Tersedia'
                      : 'Sudah Ditukar',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(color: Colors.black54),
            ),
          ),
          const Text(':  '),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ERROR STATE
  Widget _buildError() {
    return Center(
      // Scroll supaya tidak overflow di layar pendek.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal mengambil data Item Swap',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchListings,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}