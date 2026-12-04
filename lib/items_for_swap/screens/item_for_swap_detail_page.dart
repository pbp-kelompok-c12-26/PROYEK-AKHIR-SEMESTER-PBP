
import 'package:flutter/material.dart';

import '../models/item_for_swap.dart';

class ItemForSwapDetailPage extends StatelessWidget {
  final ItemForSwap item;

  const ItemForSwapDetailPage({
    super.key,
    required this.item,
  });

  static const Color navy = Color(0xFF191F63);
  static const Color pink = Color(0xFFD77BA7);
  static const Color background = Color(0xFFF7F5F1);
  static const Color textColor = Color(0xFF29263D);

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ITEM SWAP SAYA',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Detail Item Swap',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Informasi lengkap pakaian yang kamu tawarkan.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    final image = item.clothingItem.image;

    if (image.isEmpty) {
      return _imagePlaceholder();
    }

    return Image.network(
      image,
      width: double.infinity,
      height: 320,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _imagePlaceholder();
      },
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 320,
      color: const Color(0xFFF0ECF1),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.checkroom_outlined,
            size: 65,
            color: Color(0xFFAAA3B0),
          ),
          SizedBox(height: 10),
          Text(
            'Foto pakaian tidak tersedia',
            style: TextStyle(
              color: Color(0xFF777080),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: navy,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: pink.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: navy,
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF777080),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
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
      child: child,
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final clothing = item.clothingItem;
    final isAvailable = item.status == 'available';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Detail Item Swap',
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth =
              constraints.maxWidth > 760 ? 700.0 : 600.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBanner(),
                    const SizedBox(height: 22),

                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: _buildImage(),
                          ),
                          const SizedBox(height: 20),

                          Text(
                            clothing.name,
                            style: const TextStyle(
                              color: navy,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Text(
                            '${clothing.categoryLabel} • ${clothing.sizeLabel}',
                            style: const TextStyle(
                              color: Color(0xFF777080),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 18),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: isAvailable
                                  ? const Color(0xFFE5F5EB)
                                  : const Color(0xFFFFF0E2),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isAvailable
                                      ? Icons.check_circle
                                      : Icons.swap_horiz,
                                  color: isAvailable
                                      ? Colors.green.shade700
                                      : Colors.orange.shade800,
                                  size: 17,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  isAvailable
                                      ? 'Tersedia untuk Swap'
                                      : 'Sudah Ditukar',
                                  style: TextStyle(
                                    color: isAvailable
                                        ? Colors.green.shade800
                                        : Colors.orange.shade900,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Informasi Swap'),
                          const SizedBox(height: 22),

                          _buildInfoRow(
                            Icons.people_outline,
                            'Jumlah Permintaan',
                            '${item.requestCount} permintaan',
                          ),

                          _buildInfoRow(
                            Icons.location_on_outlined,
                            'Lokasi Pertemuan',
                            item.meetingLocation.isEmpty
                                ? 'Lokasi belum diisi'
                                : item.meetingLocation,
                          ),

                          if (item.postedAt != null)
                            _buildInfoRow(
                              Icons.calendar_today_outlined,
                              'Tanggal Posting',
                              _formatDate(item.postedAt!),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Informasi Pakaian'),
                          const SizedBox(height: 22),

                          _buildInfoRow(
                            Icons.checkroom_outlined,
                            'Nama Pakaian',
                            clothing.name,
                          ),

                          _buildInfoRow(
                            Icons.category_outlined,
                            'Kategori',
                            clothing.categoryLabel,
                          ),

                          _buildInfoRow(
                            Icons.straighten_outlined,
                            'Ukuran',
                            clothing.sizeLabel,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.arrow_back),
                        label: const Text(
                          'Kembali',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: navy,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
