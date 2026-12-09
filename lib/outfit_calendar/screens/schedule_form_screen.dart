import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/form_parts.dart';
import '../../widgets/app_nav.dart';
import '../data/calendar_repository.dart';
import '../models/outfit_schedule.dart';
import '../session.dart';

/// Form "Jadwalkan Outfit" / "Edit Jadwal Outfit"
/// (templates/outfit_calendar/schedule_form.html, tampil sebagai pop-up).
///
/// Mengembalikan jadwal yang tersimpan lewat `Navigator.pop`.
class ScheduleFormScreen extends StatefulWidget {
  const ScheduleFormScreen({
    super.key,
    this.existing,
    this.initialDate,
    this.repository,
  });

  /// Diisi kalau sedang mengubah jadwal; `null` kalau membuat jadwal baru.
  final OutfitSchedule? existing;

  /// Tanggal awal untuk jadwal baru (?date= di website).
  final DateTime? initialDate;
  final CalendarRepository? repository;

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  static const _required = 'This field is required.';

  final _noteController = TextEditingController();
  final _scroll = ScrollController();

  late final CalendarRepository _repo =
      widget.repository ?? CalendarRepository(context.read<WardrobeApi>());
  List<OutfitOption> _outfits = const [];
  bool _loadingOutfits = true;
  String? _loadError;

  DateTime? _date;
  int? _outfitId;

  bool _saving = false;
  String? _alert;
  Map<String, String> _errors = const {};

  bool get _isEdit => widget.existing != null;

  /// Edit jadwal yang outfit-nya sudah dihapus, tanpa memilih outfit baru:
  /// tanggal dan catatan tetap bisa diubah, riwayat pakaiannya tetap.
  bool get _keepsDeletedOutfit =>
      (widget.existing?.outfitDeleted ?? false) && _outfitId == null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final initial = existing?.date ?? widget.initialDate;
    _date = initial == null ? null : DateUtils.dateOnly(initial);
    _outfitId = existing?.outfitId;
    _noteController.text = existing?.note ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadOutfits());
  }

  @override
  void dispose() {
    _noteController.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadOutfits() async {
    setState(() {
      _loadingOutfits = true;
      _loadError = null;
    });
    try {
      final outfits = await _repo.fetchOutfits();
      if (mounted) setState(() => _outfits = outfits);
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      if (mounted) setState(() => _loadError = friendlyError(error));
    } finally {
      if (mounted) setState(() => _loadingOutfits = false);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _errors = Map.of(_errors)..remove('date');
      });
    }
  }

  Future<void> _submit() async {
    final outfitValid =
        _keepsDeletedOutfit || _outfits.any((outfit) => outfit.id == _outfitId);
    final errors = <String, String>{
      if (_date == null) 'date': _required,
      if (!outfitValid) 'outfit_id': _required,
    };
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _alert = null;
      });
      return;
    }

    setState(() {
      _saving = true;
      _alert = null;
      _errors = const {};
    });
    final navigator = Navigator.of(context);
    try {
      final note = _noteController.text.trim();
      final saved = _isEdit
          ? await _repo.update(
              widget.existing!.id,
              date: _date!,
              outfitId: _outfitId,
              note: note,
            )
          : await _repo.create(date: _date!, outfitId: _outfitId!, note: note);
      navigator.pop(saved);
    } on ApiException catch (error) {
      // Mis. {"date": "Tanggal ini sudah punya jadwal outfit. Edit jadwalnya saja."}
      if (!mounted) return;
      setState(() {
        _alert = error.fieldErrors.isEmpty ? error.message : null;
        _errors = error.fieldErrors;
      });
      _scrollToTop();
    } on NetworkException catch (error) {
      if (!mounted) return;
      setState(() => _alert = error.message);
    } on SessionExpiredException {
      if (!mounted) return;
      await goToLoginAfterSessionExpired(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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

  void _createOutfit() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    AppNav.openAddOutfit();
  }

  @override
  Widget build(BuildContext context) {
    return WardrobeFormShell(
      title: _isEdit ? 'Edit Jadwal Outfit' : 'Jadwalkan Outfit',
      alert: _alert,
      scrollController: _scroll,
      submitting: _saving,
      submitLabel: _isEdit ? 'Simpan perubahan' : 'Simpan jadwal',
      onSubmit: _submit,
      panels: [
        Center(
          child: ConstrainedBox(
            // .sw-fmodal-page--narrow
            constraints: const BoxConstraints(maxWidth: 576),
            child: WdPanel(
              title: 'Detail jadwal',
              children: [
                LabeledField(
                  label: 'Tanggal',
                  required: true,
                  error: _errors['date'],
                  child: _DateField(
                    date: _date,
                    hasError: _errors.containsKey('date'),
                    onTap: _saving ? null : _pickDate,
                  ),
                ),
                const SizedBox(height: 16),
                LabeledField(
                  label: 'Outfit',
                  required: !_keepsDeletedOutfit,
                  error: _errors['outfit_id'] ?? _loadError,
                  child: _loadingOutfits
                      ? const LinearProgressIndicator(minHeight: 2)
                      : FormSelect(
                          value: _outfitId?.toString() ?? '',
                          placeholder: _keepsDeletedOutfit
                              ? '${widget.existing!.displayName} (outfit sudah dihapus)'
                              : 'Pilih outfit',
                          hasError: _errors.containsKey('outfit_id'),
                          options: {
                            for (final outfit in _outfits)
                              '${outfit.id}': outfit.name,
                          },
                          onChanged: (value) =>
                              setState(() => _outfitId = int.tryParse(value)),
                        ),
                ),
                const SizedBox(height: 16),
                LabeledField(
                  label: 'Catatan (opsional)',
                  error: _errors['note'],
                  child: TextField(
                    controller: _noteController,
                    enabled: !_saving,
                    maxLength: 200,
                    style: WdText.body.copyWith(color: WdColors.navy),
                    decoration: wardrobeInputDecoration(
                      hint: 'mis. Kuliah, kondangan, nongkrong',
                      hasError: _errors.containsKey('note'),
                    ),
                  ),
                ),
                if (!_loadingOutfits && _loadError == null && _outfits.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('Belum ada outfit. ', style: WdText.body),
                        InkWell(
                          onTap: _createOutfit,
                          child: Text(
                            'Buat outfit di Digital Wardrobe',
                            style: WdText.body.copyWith(
                              color: WdColors.plum,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Input tanggal (input type="date"): dd/mm/yyyy, ketuk untuk memilih.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.date,
    required this.hasError,
    required this.onTap,
  });

  final DateTime? date;
  final bool hasError;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final d = date;
    final text = d == null
        ? 'dd/mm/yyyy'
        : '${d.day.toString().padLeft(2, '0')}/'
              '${d.month.toString().padLeft(2, '0')}/${d.year}';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: wardrobeInputDecoration(hasError: hasError).copyWith(
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            size: 18,
            color: WdColors.navy,
          ),
        ),
        child: Text(
          text,
          style: WdText.body.copyWith(
            color: d == null ? WdColors.placeholder : WdColors.navy,
          ),
        ),
      ),
    );
  }
}
