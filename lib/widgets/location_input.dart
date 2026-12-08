import 'package:flutter/material.dart';

import '../digital_wardrobe/wardrobe_theme.dart';
import '../digital_wardrobe/widgets/form_parts.dart';
import '../theme/pink_theme.dart';

/// Satu kabupaten/kota dari /lokasi/ (home/wilayah.py).
class WilayahLocation {
  WilayahLocation({
    required this.code,
    required this.label,
    required String city,
    required String province,
  }) : _label = _normalize(label),
       _city = _normalize(city),
       _province = _normalize(province) {
    _cityCore = _city.replaceFirst(RegExp(r'^(kabupaten|kab|kota) '), '');
  }

  final String code;
  final String label;
  final String _label;
  final String _city;
  final String _province;
  late final String _cityCore;

  factory WilayahLocation.fromJson(Map<String, dynamic> json) {
    final city = (json['city'] ?? '').toString();
    final province = (json['province'] ?? '').toString();
    final label = (json['label'] ?? '').toString();
    return WilayahLocation(
      code: (json['code'] ?? '').toString(),
      label: label.isNotEmpty ? label : '$city, $province',
      city: city,
      province: province,
    );
  }

  static String _normalize(String text) {
    const accents = {
      'à': 'a',
      'á': 'a',
      'â': 'a',
      'ä': 'a',
      'è': 'e',
      'é': 'e',
      'ê': 'e',
      'ë': 'e',
      'ì': 'i',
      'í': 'i',
      'î': 'i',
      'ï': 'i',
      'ò': 'o',
      'ó': 'o',
      'ô': 'o',
      'ö': 'o',
      'ù': 'u',
      'ú': 'u',
      'û': 'u',
      'ü': 'u',
    };
    final lower = text.toLowerCase().split('').map((c) => accents[c] ?? c);
    return lower
        .join()
        .replaceAll(RegExp(r'[^a-z0-9 ]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}

/// Pencarian sama dengan static/js/location_autocomplete.js: minimal 2 huruf,
/// semua kata harus ada di label, diurutkan (awal nama kota > nama kota >
/// awal provinsi > provinsi > lainnya) lalu abjad, maksimal 8 hasil.
List<WilayahLocation> searchLocations(
  List<WilayahLocation> locations,
  String query,
) {
  final q = WilayahLocation._normalize(query);
  if (q.length < LocationInput.minChars) return const [];
  final words = q.split(' ');
  final scored = <(int, WilayahLocation)>[];
  for (final loc in locations) {
    if (!words.every(loc._label.contains)) continue;
    var score = 5;
    if (loc._cityCore.startsWith(q) || loc._city.startsWith(q)) {
      score = 0;
    } else if (loc._city.contains(q)) {
      score = 1;
    } else if (loc._province.startsWith(q)) {
      score = 2;
    } else if (loc._province.contains(q)) {
      score = 3;
    }
    scored.add((score, loc));
  }
  scored.sort((a, b) {
    final byScore = a.$1.compareTo(b.$1);
    return byScore != 0 ? byScore : a.$2.label.compareTo(b.$2.label);
  });
  return [for (final entry in scored.take(LocationInput.maxResults)) entry.$2];
}

/// Input kab/kota dengan autocomplete (home/partials/location_input.html).
///
/// [onChanged] menerima kode terpilih, atau null kalau teks diubah tanpa
/// memilih dari daftar.
class LocationInput extends StatefulWidget {
  const LocationInput({
    required this.locations,
    required this.onChanged,
    this.initialLabel = '',
    this.placeholder = 'Ketik nama kota/kabupaten...',
    this.loading = false,
    this.loadError,
    this.onRetry,
    this.hasError = false,
    this.decoration,
    super.key,
  });

  static const minChars = 2;
  static const maxResults = 8;

  final List<WilayahLocation> locations;
  final ValueChanged<WilayahLocation?> onChanged;
  final String initialLabel;
  final String placeholder;
  final bool loading;
  final String? loadError;
  final VoidCallback? onRetry;
  final bool hasError;

  /// Gaya input pengganti (mis. .sw-input di halaman Edit Profil).
  /// Kosong = gaya input form wardrobe seperti biasa.
  final InputDecoration? decoration;

  @override
  State<LocationInput> createState() => _LocationInputState();
}

class _LocationInputState extends State<LocationInput> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialLabel,
  );
  final _focus = FocusNode();
  List<WilayahLocation> _results = const [];
  bool _picked = true;

  @override
  void initState() {
    super.initState();
    _picked = widget.initialLabel.isNotEmpty;
    _focus.addListener(() {
      if (!_focus.hasFocus) setState(() => _results = const []);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onText(String text) {
    setState(() {
      _picked = false;
      _results = searchLocations(widget.locations, text);
    });
    widget.onChanged(null);
  }

  void _pick(WilayahLocation location) {
    _controller.text = location.label;
    setState(() {
      _picked = true;
      _results = const [];
    });
    widget.onChanged(location);
    _focus.unfocus();
  }

  String? get _status {
    if (widget.loading) return 'Memuat daftar kota/kabupaten...';
    if (_picked) return null;
    final text = _controller.text.trim();
    if (text.isEmpty) return null;
    if (WilayahLocation._normalize(text).length < LocationInput.minChars) {
      return 'Ketik minimal ${LocationInput.minChars} huruf.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text.trim();
    final noMatch =
        !_picked &&
        _focus.hasFocus &&
        !widget.loading &&
        WilayahLocation._normalize(text).length >= LocationInput.minChars &&
        _results.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          focusNode: _focus,
          onChanged: _onText,
          autocorrect: false,
          style: WdText.body.copyWith(color: WdColors.navy),
          decoration:
              (widget.decoration ??
                      wardrobeInputDecoration(
                        hint: widget.placeholder,
                        hasError: widget.hasError,
                      ))
                  .copyWith(
                    suffixIcon: widget.loading
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : null,
                  ),
        ),
        if (_results.isNotEmpty || noMatch)
          TextFieldTapRegion(
            child: Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                // .location-autocomplete__list; tema pink: #FFF5F5.
                color: context.sw.menu(WdColors.white),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.sw.border(WdColors.navyAlpha(0.15)),
                ),
                boxShadow: WdShadows.large,
              ),
              child: Column(
                children: [
                  if (noMatch)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Tidak ada kota/kabupaten yang cocok dengan "$text".',
                        style: WdText.small,
                      ),
                    ),
                  for (final location in _results)
                    InkWell(
                      onTap: () => _pick(location),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            location.label,
                            style: WdText.body.copyWith(color: WdColors.navy),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (widget.loadError != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.loadError!,
                  style: WdText.small.copyWith(color: WdColors.berry),
                ),
              ),
              if (widget.onRetry != null)
                TextButton(
                  onPressed: widget.onRetry,
                  child: const Text('Coba lagi'),
                ),
            ],
          ),
        ] else if (_status != null) ...[
          const SizedBox(height: 4),
          Text(_status!, style: WdText.small),
        ],
      ],
    );
  }
}
