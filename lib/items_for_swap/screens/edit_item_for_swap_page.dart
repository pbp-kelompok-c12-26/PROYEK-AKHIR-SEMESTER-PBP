
import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../models/item_for_swap.dart';
import '../repositories/items_for_swap_repository.dart';

class EditItemForSwapPage extends StatefulWidget {
  final CookieRequest request;
  final ItemForSwap item;

  const EditItemForSwapPage({
    super.key,
    required this.request,
    required this.item,
  });

  @override
  State<EditItemForSwapPage> createState() =>
      _EditItemForSwapPageState();
}

class _EditItemForSwapPageState
    extends State<EditItemForSwapPage> {
  static const Color navy = Color(0xFF191F63);
  static const Color pink = Color(0xFFD77BA7);
  static const Color background = Color(0xFFF7F5F1);
  static const Color textColor = Color(0xFF29263D);

  late final ItemsForSwapRepository repository;
  late final TextEditingController meetingPlaceController;
  late final TextEditingController reasonController;

  List<Map<String, dynamic>> locations = [];
  String? selectedCityCode;

  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    repository = ItemsForSwapRepository(
      WardrobeApi(widget.request),
    );

    meetingPlaceController = TextEditingController(
      text: widget.item.meetingPlace,
    );

    reasonController = TextEditingController(
      text: widget.item.reason,
    );

    selectedCityCode = widget.item.meetingCityCode;

    loadLocations();
  }

  Future<void> loadLocations() async {
    try {
      final response = await repository.api.get('/lokasi/');

      if (response is Map && response['locations'] is List) {
        final data = response['locations'] as List;

        if (!mounted) return;

        setState(() {
          locations = data
              .map((e) => Map<String, dynamic>.from(e))
              .toList();

          isLoading = false;
        });
      } else {
        throw const FormatException(
          'Format data lokasi tidak valid.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Gagal mengambil data lokasi: $e';
      });
    }
  }

  Future<void> saveChanges() async {
    if (selectedCityCode == null ||
        meetingPlaceController.text.trim().isEmpty ||
        reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua kolom wajib diisi.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await repository.updateListing(
        listingId: widget.item.id,
        meetingCityCode: selectedCityCode!,
        meetingPlace: meetingPlaceController.text.trim(),
        reason: reasonController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perubahan berhasil disimpan.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan perubahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    meetingPlaceController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: navy),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE7E2E8)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE7E2E8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: pink, width: 1.6),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        text,
        style: const TextStyle(
          color: navy,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFD66F9A),
            Color(0xFFC36FAD),
            Color(0xFFA69AE8),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ITEM SWAP SAYA',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Edit Item Swap',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 25,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Perbarui informasi penawaran ${widget.item.clothingItem.name}.',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    final hasSelectedLocation = locations.any(
      (location) =>
          location['code'].toString() == selectedCityCode,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBanner(),
        const SizedBox(height: 22),

        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEDE8ED)),
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: 0.04),
                blurRadius: 18,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informasi Pertemuan',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Atur lokasi yang nyaman untuk proses pertukaran.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF777080),
                ),
              ),
              const SizedBox(height: 24),

              _buildLabel('Kota Pertemuan'),
              DropdownButtonFormField<String>(
                initialValue:
                    hasSelectedLocation ? selectedCityCode : null,
                isExpanded: true,
                decoration: _inputDecoration(
                  hint: 'Pilih kota',
                  icon: Icons.location_city_outlined,
                ),
                items: locations.map((location) {
                  return DropdownMenuItem<String>(
                    value: location['code'].toString(),
                    child: Text(
                      location['label'].toString(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCityCode = value;
                  });
                },
              ),

              const SizedBox(height: 22),

              _buildLabel('Tempat Pertemuan'),
              TextField(
                controller: meetingPlaceController,
                maxLines: 2,
                style: const TextStyle(color: textColor),
                decoration: _inputDecoration(
                  hint: 'Contoh: Stasiun, mall, atau tempat umum',
                  icon: Icons.place_outlined,
                ),
              ),

              const SizedBox(height: 22),

              _buildLabel('Alasan Swap'),
              TextField(
                controller: reasonController,
                maxLines: 4,
                style: const TextStyle(color: textColor),
                decoration: _inputDecoration(
                  hint: 'Tuliskan alasan kamu menawarkan pakaian ini.',
                  icon: Icons.description_outlined,
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navy,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: navy.withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Simpan Perubahan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Edit Item Swap',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,
        iconTheme: const IconThemeData(color: navy),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: pink),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 42,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: textColor),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                              errorMessage = null;
                            });
                            loadLocations();
                          },
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final maxWidth =
                        constraints.maxWidth > 760 ? 700.0 : 600.0;

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: maxWidth,
                          ),
                          child: _buildForm(),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
