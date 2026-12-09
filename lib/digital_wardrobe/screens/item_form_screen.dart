import 'dart:typed_data' as typed;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../data/wardrobe_api.dart';
import '../logic/wardrobe_logic.dart';
import '../models/choices.dart';
import '../models/clothing_item.dart';
import '../state/wardrobe_provider.dart';
import '../wardrobe_theme.dart';
import '../widgets/common.dart';
import '../widgets/form_parts.dart';
import '../widgets/wardrobe_image.dart';
import '../../theme/pink_theme.dart';

/// Form tambah / edit pakaian (partials/item_form_modal.html).
/// Menutup halaman dengan pesan sukses (String) supaya halaman asal bisa
/// menampilkan toast.
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({this.item, super.key});

  /// null = tambah pakaian baru.
  final ClothingItem? item;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _picker = ImagePicker();
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late final _shoeSize = TextEditingController(
    text: widget.item?.shoeSize?.toString() ?? '',
  );
  late final _description = TextEditingController(
    text: widget.item?.description ?? '',
  );
  final _scroll = ScrollController();

  late String _category = widget.item?.category ?? '';
  late String _size = widget.item?.size ?? '';
  late String _gender = widget.item?.gender ?? '';
  late String _condition = widget.item?.condition ?? '';
  late String _color = widget.item?.color ?? '';

  typed.Uint8List? _imageBytes;
  String? _imageName;
  String? _imageMime;

  Map<String, String> _errors = const {};
  String? _alert;
  bool _submitting = false;

  bool get _editing => widget.item != null;

  /// Sisi terpanjang foto setelah dikompres (cukup tajam untuk kartu & detail).
  static const double _maxPhotoSide = 1600;
  static const int _photoQuality = 85;

  @override
  void initState() {
    super.initState();
    _recoverLostImage();
  }

  @override
  void dispose() {
    _name.dispose();
    _shoeSize.dispose();
    _description.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Android bisa menutup aplikasi saat kamera/galeri terbuka (memori penuh).
  /// Foto yang sempat dipilih diambil kembali di sini.
  Future<void> _recoverLostImage() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final response = await _picker.retrieveLostData();
      final file = response.file;
      if (file != null && mounted) await _useFile(file);
    } catch (_) {
      // Tidak ada data yang hilang / plugin tidak tersedia.
    }
  }

  Future<void> _pickImage() async {
    ImageSource? source = ImageSource.gallery;
    if (!kIsWeb) {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: context.sw.surface(WdColors.white),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: WdColors.navy,
                  ),
                  title: const Text('Pilih dari galeri', style: WdText.body),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_camera_outlined,
                    color: WdColors.navy,
                  ),
                  title: const Text(
                    'Ambil foto dengan kamera',
                    style: WdText.body,
                  ),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (source == null) return;
    try {
      // Foto kamera HP modern sering > 5 MB, dan galeri iPhone memakai HEIC.
      // Dengan batas resolusi + kualitas, image_picker mengompres ulang foto
      // menjadi JPEG yang jauh di bawah 5 MB (HEIC ikut dikonversi ke JPEG).
      final file = await _picker.pickImage(
        source: source,
        maxWidth: _maxPhotoSide,
        maxHeight: _maxPhotoSide,
        imageQuality: _photoQuality,
      );
      if (file != null) await _useFile(file);
    } on PlatformException {
      if (mounted) {
        showWardrobeToast(
          context,
          'Tidak bisa membuka kamera/galeri. Periksa izin aplikasi.',
        );
      }
    }
  }

  Future<void> _useFile(XFile file) async {
    final bytes = await file.readAsBytes();
    final message = validateImageFile(
      name: file.name,
      bytes: bytes.length,
      mimeType: file.mimeType,
    );
    if (!mounted) return;
    if (message.isNotEmpty) {
      // Sama dengan form-modal.js: foto terlalu besar ditolak sebelum dikirim.
      showWardrobeToast(context, message);
      setState(() => _errors = {..._errors, 'image': message});
      return;
    }
    setState(() {
      _imageBytes = bytes;
      _imageName = file.name;
      _imageMime = imageMimeFor(file.name, file.mimeType);
      _errors = Map.of(_errors)..remove('image');
    });
  }

  void _clearError(String field) {
    if (_errors.containsKey(field)) {
      setState(() => _errors = Map.of(_errors)..remove(field));
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final input = ItemFormInput(
      name: _name.text,
      category: _category,
      size: _size,
      shoeSize: _shoeSize.text,
      gender: _gender,
      condition: _condition,
      color: _color,
      // Saat edit, foto lama selalu tersimpan di server (foto wajib saat tambah)
      // dan PATCH tidak mengubahnya kalau tidak ada foto baru. Jadi foto baru
      // tidak wajib, walaupun URL foto lama kosong atau gagal dimuat.
      hasExistingImage: _editing,
      imageName: _imageName,
      imageBytes: _imageBytes?.length,
      imageMimeType: _imageMime,
    );
    final errors = validateItemForm(input);
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _alert = 'Periksa kembali isian yang ditandai.';
      });
      _scrollToTop();
      return;
    }

    final fields = <String, String>{
      'name': _name.text.trim(),
      'category': _category,
      'gender': _gender,
      'condition': _condition,
      'color': _color,
      'description': _description.text.trim(),
      // Sepatu pakai ukuran EU, selain itu XS–XXL; ukuran yang lain dikosongkan server.
      if (input.isFootwear)
        'shoe_size': _shoeSize.text.trim()
      else
        'size': _size,
    };
    final image = _imageBytes == null
        ? null
        : UploadFile(
            field: 'image',
            bytes: _imageBytes!,
            filename: _imageName!,
            mimeType: _imageMime!,
          );

    setState(() {
      _submitting = true;
      _alert = null;
      _errors = const {};
    });
    final navigator = Navigator.of(context);
    try {
      final message = await context.read<WardrobeProvider>().saveItem(
        existing: widget.item,
        fields: fields,
        image: image,
      );
      if (!mounted) return;
      navigator.pop(message);
    } on ApiException catch (error) {
      _showServerError(error.message, error.fieldErrors);
    } on NetworkException {
      _showServerError(
        'Gagal menyimpan. Periksa koneksi lalu coba lagi.',
        const {},
      );
    } on SessionExpiredException catch (error) {
      _showServerError(error.message, const {});
    } catch (_) {
      // Balasan server tidak terduga (mis. bukan JSON): jangan diam saja.
      _showServerError('Terjadi kesalahan. Coba lagi.', const {});
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showServerError(String message, Map<String, String> fields) {
    if (!mounted) return;
    setState(() {
      _alert = message;
      _errors = fields;
    });
    showWardrobeToast(context, message);
    _scrollToTop();
  }

  void _scrollToTop() {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    final twoColumns = MediaQuery.sizeOf(context).width >= WdBreakpoints.lg;
    final photoPanel = _buildPhotoPanel();
    final infoPanel = _buildInfoPanel(wide);
    return WardrobeFormShell(
      title: _editing
          ? 'Edit ${widget.item!.name}'
          : 'Tambah penghuni lemari digitalmu',
      alert: _alert,
      scrollController: _scroll,
      submitting: _submitting,
      submitLabel: _editing ? 'Simpan perubahan' : 'Tambah ke lemari',
      onSubmit: _submit,
      panels: [
        if (twoColumns)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: photoPanel),
              const SizedBox(width: 16),
              Expanded(flex: 3, child: infoPanel),
            ],
          )
        else ...[
          photoPanel,
          const SizedBox(height: 16),
          infoPanel,
        ],
      ],
    );
  }

  Widget _buildPhotoPanel() {
    final error = _errors['image'];
    final existing = widget.item?.imageUrl ?? '';
    Widget preview;
    if (_imageBytes != null) {
      preview = Image.memory(_imageBytes!, fit: BoxFit.cover);
    } else if (existing.isNotEmpty) {
      preview = WardrobeImage(url: existing, semanticLabel: widget.item?.name);
    } else {
      preview = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_rounded, color: WdColors.navy, size: 26),
          SizedBox(height: 4),
          Text('Tambah foto', style: WdText.small),
        ],
      );
    }
    return WdPanel(
      title: 'Foto pakaian',
      children: [
        Semantics(
          button: true,
          label: 'Pilih foto pakaian',
          child: GestureDetector(
            onTap: _submitting ? null : _pickImage,
            child: CappedAspectBox(
              child: CustomPaint(
                foregroundPainter: _DashedBorderPainter(
                  color: error != null
                      ? WdColors.berry
                      : WdColors.navyAlpha(0.2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ColoredBox(
                    color: context.sw.photo(WdColors.cream),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: SizedBox.expand(
                        key: ValueKey(_imageName ?? existing),
                        child: preview,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _submitting ? null : _pickImage,
            icon: const Icon(Icons.upload_rounded, size: 16),
            label: const Text('Pilih foto'),
            style: OutlinedButton.styleFrom(
              foregroundColor: WdColors.navy,
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              textStyle: WdText.small.copyWith(fontWeight: FontWeight.w600),
              side: BorderSide(color: WdColors.navyAlpha(0.2)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        if (_imageName != null) ...[
          const SizedBox(height: 8),
          Text(_imageName!, style: WdText.small.copyWith(color: WdColors.navy)),
        ],
        const SizedBox(height: 16),
        const Text('JPG atau PNG · maks. 5 MB per foto', style: WdText.small),
        if (error != null) ...[
          const SizedBox(height: 8),
          Text(error, style: WdText.small.copyWith(color: WdColors.berry)),
        ],
      ],
    );
  }

  Widget _buildInfoPanel(bool wide) {
    final isFootwear = _category == 'footwear';
    final sizeField = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: isFootwear
          ? LabeledField(
              key: const ValueKey('shoe'),
              label: 'Ukuran sepatu (EU)',
              required: true,
              error: _errors['shoe_size'],
              child: TextField(
                controller: _shoeSize,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                style: WdText.body.copyWith(color: WdColors.navy),
                onChanged: (_) => _clearError('shoe_size'),
                decoration: wardrobeInputDecoration(
                  hint: 'Contoh: 38',
                  hasError: _errors['shoe_size'] != null,
                ),
              ),
            )
          : LabeledField(
              key: const ValueKey('size'),
              label: 'Ukuran',
              required: true,
              error: _errors['size'],
              child: FormSelect(
                value: _size,
                options: WardrobeChoices.sizes,
                placeholder: WardrobeChoices.placeholders['size']!,
                hasError: _errors['size'] != null,
                onChanged: (value) {
                  setState(() => _size = value);
                  _clearError('size');
                },
              ),
            ),
    );

    LabeledField select(
      String field,
      String label,
      String value,
      Map<String, String> options,
      ValueChanged<String> onChanged,
    ) {
      return LabeledField(
        label: label,
        required: true,
        error: _errors[field],
        child: FormSelect(
          value: value,
          options: options,
          placeholder: WardrobeChoices.placeholders[field]!,
          hasError: _errors[field] != null,
          onChanged: (selected) {
            onChanged(selected);
            _clearError(field);
          },
        ),
      );
    }

    return WdPanel(
      title: 'Informasi pakaian',
      children: [
        LabeledField(
          label: 'Nama pakaian',
          required: true,
          error: _errors['name'],
          child: TextField(
            controller: _name,
            maxLength: maxNameLength,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            style: WdText.body.copyWith(color: WdColors.navy),
            onChanged: (_) => _clearError('name'),
            decoration: wardrobeInputDecoration(
              hint: 'Contoh: Kemeja linen krem',
              hasError: _errors['name'] != null,
            ),
          ),
        ),
        const SizedBox(height: 16),
        FormRow(
          wide: wide,
          children: [
            select(
              'category',
              'Kategori',
              _category,
              WardrobeChoices.categories,
              (value) {
                setState(() => _category = value);
                _clearError(value == 'footwear' ? 'shoe_size' : 'size');
              },
            ),
            sizeField,
            select(
              'gender',
              'Gender pakaian',
              _gender,
              WardrobeChoices.genders,
              (value) => setState(() => _gender = value),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FormRow(
          wide: wide,
          children: [
            select(
              'condition',
              'Kondisi',
              _condition,
              WardrobeChoices.conditions,
              (value) => setState(() => _condition = value),
            ),
            select(
              'color',
              'Warna',
              _color,
              WardrobeChoices.colors,
              (value) => setState(() => _color = value),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Deskripsi',
          error: _errors['description'],
          child: TextField(
            controller: _description,
            minLines: 4,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            style: WdText.body.copyWith(color: WdColors.navy),
            decoration: wardrobeInputDecoration(
              hint: 'Ceritakan catatan, bahan, ukuran detail, dan tanda pemakaian...',
            ),
          ),
        ),
      ],
    );
  }
}

/// Garis putus-putus area foto (border-style: dashed).
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(12),
        ).deflate(0.5),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 5), paint);
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
