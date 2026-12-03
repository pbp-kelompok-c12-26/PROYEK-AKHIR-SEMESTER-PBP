import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../data/calendar_repository.dart';
import '../models/outfit_schedule.dart';
import '../session.dart';

/// Form tambah atau ubah jadwal outfit.
///
/// Mengembalikan `true` lewat `Navigator.pop` kalau jadwal berhasil disimpan,
/// supaya halaman kalender tahu harus memuat ulang data.
class ScheduleFormScreen extends StatefulWidget {
  const ScheduleFormScreen({super.key, this.existing, this.initialDate});

  /// Diisi kalau sedang mengubah jadwal; `null` kalau membuat jadwal baru.
  final OutfitSchedule? existing;

  /// Tanggal awal untuk jadwal baru (tanggal yang dipilih di kalender).
  final DateTime? initialDate;

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  late final CalendarRepository _repo;
  late Future<List<OutfitOption>> _outfitsFuture;
  late DateTime _date;
  int? _outfitId;

  bool _saving = false;
  String? _alert;
  Map<String, String> _fieldErrors = const {};

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _repo = CalendarRepository(context.read<CookieRequest>());
    _outfitsFuture = _loadOutfits();

    final existing = widget.existing;
    _date = DateUtils.dateOnly(
      existing?.date ?? widget.initialDate ?? DateTime.now(),
    );
    _outfitId = existing?.outfitId;
    _noteController.text = existing?.note ?? '';
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<List<OutfitOption>> _loadOutfits() async {
    try {
      return await _repo.fetchOutfits();
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
      rethrow;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _fieldErrors = Map.of(_fieldErrors)..remove('date');
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _alert = null;
      _fieldErrors = const {};
    });

    try {
      final note = _noteController.text.trim();
      if (_isEdit) {
        await _repo.update(
          widget.existing!.id,
          date: _date,
          outfitId: _outfitId!,
          note: note,
        );
      } else {
        await _repo.create(date: _date, outfitId: _outfitId!, note: note);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      // Mis. {"date": "Tanggal ini sudah punya jadwal outfit..."}
      if (!mounted) return;
      setState(() {
        _alert = error.message;
        _fieldErrors = error.fieldErrors;
      });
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

  @override
  Widget build(BuildContext context) {
    return WardrobeTheme(
      child: Scaffold(
        backgroundColor: WdColors.cream,
        appBar: AppBar(
          backgroundColor: WdColors.cream,
          foregroundColor: WdColors.navy,
          title: Text(
            _isEdit ? 'Ubah Jadwal Outfit' : 'Jadwalkan Outfit',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: FutureBuilder<List<OutfitOption>>(
          future: _outfitsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _MessageView(
                icon: Icons.cloud_off_outlined,
                message: friendlyError(snapshot.error),
                actionLabel: 'Coba lagi',
                onAction: () => setState(() {
                  _outfitsFuture = _loadOutfits();
                }),
              );
            }

            final outfits = snapshot.data ?? const <OutfitOption>[];
            if (outfits.isEmpty) {
              return const _MessageView(
                icon: Icons.checkroom_outlined,
                message:
                    'Kamu belum punya outfit. Buat outfit dulu di tab Lemari, '
                    'lalu kembali ke sini untuk menjadwalkannya.',
              );
            }
            return _buildForm(outfits);
          },
        ),
      ),
    );
  }

  Widget _buildForm(List<OutfitOption> outfits) {
    final scheme = Theme.of(context).colorScheme;
    // Dropdown error kalau nilainya tidak ada di daftar (mis. outfit lama
    // sudah dihapus), jadi pakai null supaya user memilih ulang.
    final selectedId = outfits.any((outfit) => outfit.id == _outfitId)
        ? _outfitId
        : null;

    final width = MediaQuery.sizeOf(context).width;
    // .cal-page--form: lebar maks. 36rem (576 px) di tengah layar
    final side = width > 616 ? (width - 576) / 2 : 20.0;
    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.fromLTRB(side, 20, side, 20),
        children: [
          if (_alert != null)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _alert!,
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
          if (_isEdit && widget.existing!.outfitDeleted)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'Outfit "${widget.existing!.displayName}" sudah dihapus. '
                'Pilih outfit lain untuk jadwal ini.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),

          // 1. Tanggal
          InkWell(
            onTap: _saving ? null : _pickDate,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Tanggal',
                border: const OutlineInputBorder(),
                suffixIcon: const Icon(Icons.calendar_today_outlined),
                errorText: _fieldErrors['date'],
              ),
              child: Text(formatLongDate(_date)),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Outfit
          DropdownButtonFormField<int>(
            initialValue: selectedId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Outfit',
              border: const OutlineInputBorder(),
              errorText: _fieldErrors['outfit_id'],
            ),
            items: [
              for (final outfit in outfits)
                DropdownMenuItem<int>(
                  value: outfit.id,
                  child: Text(outfit.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: _saving
                ? null
                : (value) => setState(() => _outfitId = value),
            validator: (value) => value == null ? 'Pilih outfit.' : null,
          ),
          const SizedBox(height: 16),

          // 3. Catatan (opsional)
          TextFormField(
            controller: _noteController,
            enabled: !_saving,
            maxLength: 200,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Catatan (opsional)',
              hintText: 'Contoh: presentasi, acara kampus',
              border: const OutlineInputBorder(),
              errorText: _fieldErrors['note'],
            ),
          ),
          const SizedBox(height: 8),

          FilledButton(
            onPressed: _saving ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: WdColors.btnNavy,
              foregroundColor: WdColors.white,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Jadwal'),
          ),
        ],
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
