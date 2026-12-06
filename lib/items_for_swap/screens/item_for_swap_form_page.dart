import 'package:flutter/material.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/form_parts.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';
import '../../widgets/location_input.dart';
import '../items_for_swap_routes.dart';
import '../models/item_for_swap.dart';
import '../repositories/items_for_swap_repository.dart';
import '../widgets/swap_dialogs.dart';
import '../../theme/pink_theme.dart';

/// Form tambah / edit item swap (templates/items_for_swap/form.html).
class ItemForSwapFormPage extends StatefulWidget {
  const ItemForSwapFormPage({this.listing, this.repository, super.key});

  /// null = tambah, selain itu edit listing ini.
  final ItemForSwap? listing;
  final ItemsForSwapRepository? repository;

  bool get isEdit => listing != null;

  @override
  State<ItemForSwapFormPage> createState() => _ItemForSwapFormPageState();
}

class _ItemForSwapFormPageState extends State<ItemForSwapFormPage> {
  static const _requiredMessage = 'This field is required.';
  static const _pickMessage = 'Pilih lokasi dari daftar rekomendasi.';

  late final ItemsForSwapRepository _repository =
      widget.repository ?? itemsForSwapRepositoryOf(context);
  final _place = TextEditingController();
  final _reason = TextEditingController();
  final _scroll = ScrollController();

  List<SwapCandidate> _candidates = const [];
  List<WilayahLocation> _locations = const [];
  bool _loadingCandidates = true;
  bool _loadingLocations = true;
  String? _locationsError;
  String? _candidatesError;

  int? _selectedId;

  /// Kode kab/kota yang baru dipilih. Saat edit tanpa mengubah lokasi tetap
  /// null dan lokasi lama dipakai (sama dengan initial di ItemForSwapEditForm).
  String? _cityCode;
  late bool _keepOldCity;
  late String _cityLabel;

  bool _submitting = false;
  String? _alert;
  Map<String, String> _errors = const {};

  @override
  void initState() {
    super.initState();
    final listing = widget.listing;
    _cityLabel = listing == null || listing.meetingCity.isEmpty
        ? ''
        : '${listing.meetingCity}, ${listing.meetingProvince}';
    _keepOldCity = _cityLabel.isNotEmpty;
    if (listing != null) {
      _place.text = listing.meetingPlace;
      _reason.text = listing.reason;
      _loadingCandidates = false;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadCandidates());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLocations());
  }

  @override
  void dispose() {
    _place.dispose();
    _reason.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadCandidates() async {
    setState(() {
      _loadingCandidates = true;
      _candidatesError = null;
    });
    try {
      final items = await _repository.fetchCandidates();
      if (!mounted) return;
      setState(() => _candidates = items);
    } catch (error) {
      if (!mounted) return;
      setState(() => _candidatesError = _messageOf(error));
    } finally {
      if (mounted) setState(() => _loadingCandidates = false);
    }
  }

  Future<void> _loadLocations() async {
    setState(() {
      _loadingLocations = true;
      _locationsError = null;
    });
    try {
      final locations = await _repository.fetchLocations();
      if (!mounted) return;
      setState(() => _locations = locations);
    } catch (_) {
      if (!mounted) return;
      setState(() => _locationsError = locationsErrorMessage);
    } finally {
      if (mounted) setState(() => _loadingLocations = false);
    }
  }

  SwapCandidate? get _selected {
    for (final item in _candidates) {
      if (item.id == _selectedId) return item;
    }
    return null;
  }

  /// Validasi yang sama dengan form web sebelum dikirim.
  Map<String, String> _validate() {
    final errors = <String, String>{};
    if (!widget.isEdit && _selectedId == null) {
      errors['clothing_item_id'] = _requiredMessage;
    }
    if (_cityCode == null && !_keepOldCity) {
      errors['meeting_city_code'] = _pickMessage;
    }
    if (_place.text.trim().isEmpty) {
      errors['meeting_place'] = _requiredMessage;
    }
    return errors;
  }

  Future<void> _submit() async {
    final errors = _validate();
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _alert = null;
      });
      _scrollToTop();
      return;
    }
    setState(() => _errors = const {});
    if (!widget.isEdit) {
      final ok = await confirmPublish(context, name: _selected!.label);
      if (!ok || !mounted) return;
    }

    setState(() {
      _submitting = true;
      _alert = null;
    });
    final navigator = Navigator.of(context);
    try {
      if (widget.isEdit) {
        await _repository.updateListing(
          listingId: widget.listing!.id,
          meetingCityCode: _cityCode,
          meetingPlace: _place.text.trim(),
          reason: _reason.text.trim(),
        );
        navigator.pop('Perubahan disimpan.');
      } else {
        await _repository.createListing(
          clothingItemId: _selectedId!,
          meetingCityCode: _cityCode!,
          meetingPlace: _place.text.trim(),
          reason: _reason.text.trim(),
        );
        ItemsForSwapNav.notifyChanged();
        navigator.pop('Pakaian berhasil ditambahkan ke items for swap.');
      }
    } on ApiException catch (error) {
      _showServerError(
        error.fieldErrors.isEmpty ? error.message : null,
        error.fieldErrors,
      );
    } catch (error) {
      _showServerError(_messageOf(error), const {});
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showServerError(String? message, Map<String, String> fields) {
    if (!mounted) return;
    setState(() {
      _alert = message ?? fields['detail'] ?? fields['non_field_errors'];
      _errors = fields;
    });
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

  static String _messageOf(Object error) {
    if (error is ApiException) return error.message;
    if (error is NetworkException) return error.message;
    if (error is SessionExpiredException) return error.message;
    if (error is FormatException) return error.message;
    return 'Terjadi kesalahan. Coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final wide = MediaQuery.sizeOf(context).width >= WdBreakpoints.md;
    return WardrobeFormShell(
      title: widget.isEdit
          ? 'Edit penawaran ${listing!.clothingItem.name}'
          : 'Tambahkan pakaian untuk ditukar',
      alert: _alert,
      scrollController: _scroll,
      submitting: _submitting,
      submitLabel: widget.isEdit
          ? 'Simpan perubahan'
          : 'Tambah ke items for swap',
      onSubmit: _submit,
      panels: [
        WdPanel(title: 'Pakaian terpilih', children: [_preview()]),
        const SizedBox(height: 16),
        WdPanel(
          title: 'Informasi item',
          children: [
            if (widget.isEdit)
              LabeledField(
                label: 'Pakaian',
                child: TextField(
                  enabled: false,
                  controller: TextEditingController(
                    text: listing!.clothingItem.name,
                  ),
                  style: WdText.body.copyWith(color: WdColors.slate),
                  decoration: wardrobeInputDecoration(),
                ),
              )
            else
              LabeledField(
                label: 'Tambahkan pakaian',
                required: true,
                error: _errors['clothing_item_id'] ?? _candidatesError,
                child: _loadingCandidates
                    ? const LinearProgressIndicator(minHeight: 2)
                    : FormSelect(
                        value: _selectedId?.toString() ?? '',
                        placeholder: 'Pilih pakaian',
                        hasError: _errors.containsKey('clothing_item_id'),
                        options: {
                          for (final item in _candidates)
                            '${item.id}': item.label,
                        },
                        onChanged: (value) =>
                            setState(() => _selectedId = int.tryParse(value)),
                      ),
              ),
            const SizedBox(height: 16),
            FormRow(
              wide: wide,
              children: [
                LabeledField(
                  label: 'Kota/kabupaten bertemu',
                  required: true,
                  error: _errors['meeting_city_code'],
                  child: LocationInput(
                    locations: _locations,
                    initialLabel: _cityLabel,
                    placeholder: 'Ketik kota/kabupaten, mis. Depok',
                    loading: _loadingLocations,
                    loadError: _locationsError,
                    onRetry: _loadLocations,
                    hasError: _errors.containsKey('meeting_city_code'),
                    onChanged: (location) => setState(() {
                      _cityCode = location?.code;
                      _keepOldCity = false;
                    }),
                  ),
                ),
                LabeledField(
                  label: 'Detail tempat bertemu',
                  required: true,
                  error: _errors['meeting_place'],
                  child: TextField(
                    controller: _place,
                    maxLength: 150,
                    style: WdText.body.copyWith(color: WdColors.navy),
                    decoration: wardrobeInputDecoration(
                      hint: 'Mis. Stasiun UI atau Margo City',
                      hasError: _errors.containsKey('meeting_place'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Deskripsi (opsional)',
              error: _errors['reason'],
              child: TextField(
                controller: _reason,
                minLines: 4,
                maxLines: 6,
                style: WdText.body.copyWith(color: WdColors.navy),
                decoration: wardrobeInputDecoration(
                  hint: 'Ceritakan tentang pakaian ini, apa keinginan penukaranmu, dan lainnya...',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// .sw-fpreview: foto pakaian terpilih, nama (tanpa foto), atau teks petunjuk.
  Widget _preview() {
    final listing = widget.listing;
    final String photo;
    final String text;
    if (listing != null) {
      photo = listing.photoUrl;
      text = listing.clothingItem.name;
    } else {
      final selected = _selected;
      photo = selected?.photoUrl ?? '';
      text =
          selected?.label ??
          'Tambahkan pakaian dari wardrobe-mu untuk melihat pratinjau';
    }
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.sw.info(WdColors.cream),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.sw.infoBorder(WdColors.navyAlpha(0.1)),
          ),
        ),
        alignment: Alignment.center,
        child: photo.isNotEmpty
            ? WardrobeImage(url: photo, semanticLabel: text)
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: WdText.body,
                ),
              ),
      ),
    );
  }
}
