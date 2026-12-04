
import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/models/clothing_item.dart';
import '../repositories/items_for_swap_repository.dart';

class AddItemForSwapPage extends StatefulWidget {
  final CookieRequest request;

  const AddItemForSwapPage({
    super.key,
    required this.request,
  });

  @override
  State<AddItemForSwapPage> createState() =>
      _AddItemForSwapPageState();
}

class _AddItemForSwapPageState
    extends State<AddItemForSwapPage> {
  static const Color primaryColor = Color(0xFF8D4964);
  static const Color backgroundColor = Color(0xFFF7F7F7);

  late final WardrobeApi api;
  late final ItemsForSwapRepository repository;

  final TextEditingController cityController =
      TextEditingController();
  final TextEditingController placeController =
      TextEditingController();
  final TextEditingController reasonController =
      TextEditingController();

  List<ClothingItem> wardrobeItems = [];
  List<Map<String, dynamic>> locations = [];
  List<Map<String, dynamic>> suggestions = [];

  ClothingItem? selectedItem;
  String? selectedCityCode;

  bool isLoading = true;
  bool isSubmitting = false;
  bool isLoadingLocations = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    api = WardrobeApi(widget.request);
    repository = ItemsForSwapRepository(api);

    fetchWardrobeItems();
    fetchLocations();
  }

  @override
  void dispose() {
    cityController.dispose();
    placeController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  Future<void> fetchWardrobeItems() async {
    try {
      final response =
          await api.get('/api/digital-wardrobe/items/');

      dynamic rawItems = response;

      if (response is Map) {
        rawItems = response['results'] ?? response['data'];
      }

      if (rawItems is! List) {
        throw const FormatException(
          'Format daftar pakaian tidak dikenali.',
        );
      }

      final items = rawItems
          .whereType<Map>()
          .map(
            (json) => ClothingItem.fromJson(
              Map<String, dynamic>.from(json),
            ),
          )
          .where(
            (item) =>
                !item.isDeleted &&
                !item.isListedForSwap,
          )
          .toList();

      if (!mounted) return;

      setState(() {
        wardrobeItems = items;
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

  Future<void> fetchLocations() async {
    setState(() {
      isLoadingLocations = true;
    });

    try {
      final response = await api.get('/lokasi/');

      if (response is! Map) {
        throw const FormatException(
          'Format data lokasi tidak dikenali.',
        );
      }

      final rawLocations = response['locations'];

      if (rawLocations is! List) {
        throw const FormatException(
          'Daftar kota/kabupaten tidak tersedia.',
        );
      }

      if (response['error'] == true) {
        throw Exception(
          'Data wilayah sedang tidak dapat dimuat.',
        );
      }

      if (!mounted) return;

      setState(() {
        locations = rawLocations
            .whereType<Map>()
            .map(
              (item) =>
                  Map<String, dynamic>.from(item),
            )
            .toList();

        isLoadingLocations = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingLocations = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat data kota: $e',
          ),
        ),
      );
    }
  }

  void searchCity(String query) {
    setState(() {
      selectedCityCode = null;

      if (query.trim().length < 2) {
        suggestions = [];
        return;
      }

      final normalizedQuery =
          query.toLowerCase().trim();

      suggestions = locations.where((location) {
        final label =
            (location['label'] ?? '')
                .toString()
                .toLowerCase();

        final city =
            (location['city'] ?? '')
                .toString()
                .toLowerCase();

        final province =
            (location['province'] ?? '')
                .toString()
                .toLowerCase();

        return label.contains(normalizedQuery) ||
            city.contains(normalizedQuery) ||
            province.contains(normalizedQuery);
      }).take(8).toList();
    });
  }

  void selectCity(Map<String, dynamic> location) {
    setState(() {
      selectedCityCode =
          location['code']?.toString();

      cityController.text =
          location['label']?.toString() ?? '';

      suggestions = [];
    });

    FocusScope.of(context).unfocus();
  }

  Future<void> submitListing() async {
    if (selectedItem == null) {
      showMessage('Pilih pakaian terlebih dahulu.');
      return;
    }

    if (selectedCityCode == null ||
        selectedCityCode!.isEmpty) {
      showMessage(
        'Pilih kota/kabupaten dari daftar rekomendasi.',
      );
      return;
    }

    if (placeController.text.trim().isEmpty) {
      showMessage('Detail tempat wajib diisi.');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      await repository.createListing(
        clothingItemId: selectedItem!.id,
        meetingCityCode: selectedCityCode!,
        meetingPlace: placeController.text.trim(),
        reason: reasonController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pakaian berhasil ditambahkan ke Item Swap.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      showMessage('Gagal menambahkan item: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Tambah Item Swap',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            )
          : errorMessage != null
              ? buildError()
              : buildForm(),
    );
  }

  Widget buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildInfoBanner(),
          const SizedBox(height: 22),

          const Text(
            'Pilih pakaian dari lemari',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih pakaian yang ingin kamu tawarkan untuk swap.',
            style: TextStyle(
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 14),

          if (wardrobeItems.isEmpty)
            buildEmptyWardrobe()
          else
            ...wardrobeItems.map(buildClothingCard),

          const SizedBox(height: 24),

          buildSectionTitle('Lokasi Pertemuan'),
          const SizedBox(height: 14),

          buildFieldLabel('Kota/kabupaten bertemu *'),
          const SizedBox(height: 8),
          buildCityAutocomplete(),

          const SizedBox(height: 18),

          buildFieldLabel('Detail tempat bertemu *'),
          const SizedBox(height: 8),
          TextField(
            controller: placeController,
            decoration: inputDecoration(
              'Mis. Stasiun UI atau Margo City',
              Icons.place_outlined,
            ),
            maxLength: 150,
          ),

          const SizedBox(height: 18),

          buildFieldLabel('Deskripsi (opsional)'),
          const SizedBox(height: 8),
          TextField(
            controller: reasonController,
            maxLines: 4,
            decoration: inputDecoration(
              'Ceritakan tentang pakaian ini, keinginan penukaranmu, dan lainnya...',
              Icons.description_outlined,
            ),
          ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: isSubmitting ||
                      selectedItem == null
                  ? null
                  : submitListing,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    Colors.grey.shade400,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Tambahkan ke Item Swap',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF5EAF0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE7CEDB),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: primaryColor,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pakaian yang ditambahkan akan berpindah '
              'dari lemari pribadi ke daftar Item Swap. '
              'Kamu masih bisa mengembalikannya nanti.',
              style: TextStyle(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
    );
  }

  InputDecoration inputDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: primaryColor),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: primaryColor,
          width: 1.5,
        ),
      ),
    );
  }

  Widget buildCityAutocomplete() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: cityController,
          onChanged: searchCity,
          decoration: inputDecoration(
            isLoadingLocations
                ? 'Memuat data kota...'
                : 'Ketik nama kota/kabupaten...',
            Icons.location_city_outlined,
          ).copyWith(
            suffixIcon: isLoadingLocations
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    ),
                  )
                : selectedCityCode != null
                    ? const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      )
                    : null,
          ),
        ),

        if (selectedCityCode == null &&
            cityController.text.trim().isNotEmpty &&
            cityController.text.trim().length >= 2)
          if (suggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
              ),
              child: Column(
                children: suggestions.map((location) {
                  return ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: primaryColor,
                    ),
                    title: Text(
                      location['label'].toString(),
                    ),
                    onTap: () => selectCity(location),
                  );
                }).toList(),
              ),
            )
          else if (!isLoadingLocations)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Tidak ada kota/kabupaten yang cocok. '
                'Coba kata kunci lain.',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 12,
                ),
              ),
            ),

        if (selectedCityCode != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                const Icon(
                  Icons.verified,
                  color: Colors.green,
                  size: 15,
                ),
                const SizedBox(width: 5),
                Text(
                  'Lokasi berhasil dipilih dari daftar wilayah.',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget buildClothingCard(ClothingItem item) {
    final isSelected = selectedItem?.id == item.id;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedItem = item;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? primaryColor
                : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: item.imageUrl.isNotEmpty
                  ? Image.network(
                      item.imageUrl,
                      width: 85,
                      height: 95,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          imagePlaceholder(),
                    )
                  : imagePlaceholder(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${item.categoryLabel} • ${item.sizeLabel}',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.condition,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected
                  ? primaryColor
                  : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget imagePlaceholder() {
    return Container(
      width: 85,
      height: 95,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey,
        size: 30,
      ),
    );
  }

  Widget buildEmptyWardrobe() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            Icons.checkroom_outlined,
            size: 45,
            color: Colors.grey.shade500,
          ),
          const SizedBox(height: 10),
          const Text(
            'Tidak ada pakaian yang tersedia',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Tambahkan pakaian terlebih dahulu ke Digital Wardrobe.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal mengambil pakaian dari lemari.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage ?? '',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchWardrobeItems,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
