import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';
import '../../items_for_swap/items_for_swap_routes.dart';
import '../../account/screens/account_settings_screen.dart';
import '../data/swap_request_repository.dart';
import '../logic/swap_request_logic.dart';
import '../models/swap_request.dart';
import '../swap_request_routes.dart';
import '../widgets/swap_dialogs.dart';
import '../widgets/swap_parts.dart';
import '../../theme/pink_theme.dart';
import '../../widgets/not_found_view.dart';

/// Detail swap request (templates/swap_requests/detail.html + partials/detail_state.html).
/// Tampilan berbeda untuk pengirim (requester) dan pemilik pakaian (owner).
class SwapRequestDetailScreen extends StatefulWidget {
  const SwapRequestDetailScreen({
    required this.swapId,
    this.repository,
    super.key,
  });

  final int swapId;
  final SwapRequestRepository? repository;

  @override
  State<SwapRequestDetailScreen> createState() =>
      _SwapRequestDetailScreenState();
}

class _SwapRequestDetailScreenState extends State<SwapRequestDetailScreen> {
  late final SwapRequestRepository _repository =
      widget.repository ?? swapRepositoryOf(context);

  SwapRequest? _swap;
  String? _error;

  /// Server menjawab 404: swap request sudah dihapus / tidak ada.
  bool _notFound = false;

  /// Aksi yang sedang diproses ('delete', 'accept', 'reject', 'confirm').
  String? _busy;
  String _choice = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final swap = await _repository.fetchDetail(widget.swapId);
      if (!mounted) return;
      setState(() {
        _swap = swap;
        _error = null;
        _notFound = false;
        _choice = swap.myConfirmation;
      });
      // Detail menandai notifikasi sudah dilihat: perbarui badge tab Request.
      refreshSwapBadge(context);
    } catch (error) {
      if (!mounted) return;
      if (_swap == null) {
        setState(() {
          _error = swapErrorMessage(error);
          _notFound = isNotFoundError(error);
        });
        // Halaman "tidak tersedia" sudah menjelaskan, tidak perlu toast lagi.
        if (_notFound) return;
      }
      await handleSwapError(context, error);
    }
  }

  /// Jalankan aksi tulis, tampilkan toast, lalu muat ulang detail.
  Future<void> _run(String key, Future<String> Function() action) async {
    if (_busy != null) return;
    setState(() => _busy = key);
    try {
      final message = await action();
      if (mounted) showWardrobeToast(context, message);
    } catch (error) {
      if (mounted) await handleSwapError(context, error);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
    await _load();
  }

  Future<void> _delete(SwapRequest swap) async {
    final ok = await showSwapConfirmDialog(
      context,
      text: deleteConfirmText(swap),
      danger: true,
    );
    if (!ok || !mounted || _busy != null) return;
    setState(() => _busy = 'delete');
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await _repository.delete(swap.id);
      showWardrobeToastOn(messenger, 'Swap request dihapus dari daftar kamu.');
      // Sama dengan redirect ke daftar Permintaan Swap setelah hapus.
      navigator.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = null);
      await handleSwapError(context, error);
      await _load();
    }
  }

  Future<void> _edit(SwapRequest swap) async {
    final saved = await openSwapRequestEdit(context, swap.id);
    if (saved == true) await _load();
  }

  Future<void> _respond(SwapRequest swap, String action) async {
    final accept = action == 'accept';
    final ok = await showSwapConfirmDialog(
      context,
      text: accept
          ? 'Setujui swap ini? Request lain tetap pada statusnya, tetapi tidak bisa diterima selama salah satu pakaian masih dalam pertukaran ini.'
          : 'Tolak request ${swap.code} dari @${swap.other.username}?',
      yesLabel: accept ? 'Ya, setujui' : 'Ya, tolak',
      danger: !accept,
    );
    if (!ok || !mounted) return;
    await _run(action, () async {
      await _repository.respond(swap.id, action);
      return accept
          ? 'Swap disetujui. Hubungi pengirim untuk mengatur pertukaran.'
          : 'Swap request ditolak.';
    });
  }

  Future<void> _confirm(SwapRequest swap) async {
    if (_choice.isEmpty) {
      showWardrobeToast(context, 'Pilih opsi terlebih dahulu.');
      return;
    }
    final ok = await showSwapConfirmDialog(
      context,
      text: 'Simpan pilihanmu? Memilih Batalkan swap langsung membatalkan pertukaran ini.',
      yesLabel: 'Ya, simpan',
    );
    if (!ok || !mounted) return;
    await _run('confirm', () async {
      final updated = await _repository.confirm(swap.id, _choice);
      return confirmResultMessage(updated);
    });
  }

  Future<void> _openListing(int listingId) async {
    await openListingDetail(context, listingId);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final swap = _swap;
    return Scaffold(
      backgroundColor: context.sw.page(WdColors.cream),
      body: SafeArea(
        child: RefreshIndicator(
          color: WdColors.berry,
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              const SwapBackLink(),
              const SizedBox(height: 24),
              if (swap == null && _error == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 64),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (swap == null && _notFound)
                const NotFoundView(
                  title: 'Swap request ini sudah tidak tersedia',
                  text:
                      'Request ini mungkin sudah dibatalkan atau dihapus, atau '
                      'tautannya salah. Cek daftar Permintaan Swap untuk '
                      'request yang masih aktif.',
                )
              else if (swap == null)
                EmptyState(
                  title: 'Request belum bisa dimuat',
                  text: _error!,
                  action: HoloButton(
                    label: 'Coba lagi',
                    icon: Icons.refresh_rounded,
                    onPressed: () {
                      setState(() => _error = null);
                      _load();
                    },
                  ),
                )
              else
                ..._content(swap),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(SwapRequest swap) {
    final other = swap.other;
    final meRequester = swap.isRequester;
    return [
      _Head(
        swap: swap,
        busy: _busy == 'delete',
        onDelete: () => _delete(swap),
        onEdit: () => _edit(swap),
      ),
      const SizedBox(height: 24),
      // Overview: kiri pakaian yang kamu dapat, kanan pakaian yang kamu berikan.
      SwapPanel(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Overview Pertukaran',
              style: WdText.title.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            _PartyCard(
              person: other,
              item: meRequester ? swap.requestedItem : swap.offeredItem,
              name: meRequester ? swap.requestedItemName : swap.offeredItemName,
              caption: meRequester
                  ? '${other.displayName} akan memberikan ke kamu'
                  : '${other.displayName} menawarkan',
            ),
            const SizedBox(height: 16),
            const Center(
              child: SvgStrokeIcon(
                SvgStrokeIcon.swapArrows,
                size: 32,
                rotate: 1,
              ),
            ),
            const SizedBox(height: 16),
            _PartyCard(
              person: swap.me,
              item: meRequester ? swap.offeredItem : swap.requestedItem,
              name: meRequester ? swap.offeredItemName : swap.requestedItemName,
              caption: 'Kamu memberikan',
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      // Pesan
      SwapPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              meRequester
                  ? const TextSpan(text: 'Pesan kamu')
                  : TextSpan(
                      children: [
                        const TextSpan(text: 'Pesan dari '),
                        TextSpan(
                          text: other.displayName,
                          style: const TextStyle(color: WdColors.plum),
                        ),
                      ],
                    ),
              style: _heading,
            ),
            const SizedBox(height: 12),
            Text(
              swap.message.isNotEmpty
                  ? '“${swap.message}”'
                  : 'Tidak ada pesan.',
              style: WdText.body.copyWith(height: 1.625),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _statusPanel(swap),
      if (showConfirmations(swap)) ...[
        const SizedBox(height: 16),
        _confirmPanel(swap),
      ],
    ];
  }

  static final _heading = WdText.body.copyWith(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w800,
    color: WdColors.navy,
  );

  Widget _statusPanel(SwapRequest swap) {
    final other = swap.other;
    final listingId = swap.requestedListingId;
    final children = <Widget>[
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Status Request', style: _heading),
          SwapStatusBadge(status: swap.status),
        ],
      ),
      Text(swap.statusNote, style: WdText.body.copyWith(height: 1.625)),
      Align(
        alignment: Alignment.centerLeft,
        child: listingId == null
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: context.sw.info(WdColors.cream),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Detail item untuk swap sudah tidak tersedia',
                  style: WdText.small.copyWith(
                    fontWeight: FontWeight.w600,
                    color: WdColors.slate.withValues(alpha: 0.7),
                  ),
                ),
              )
            : Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _openListing(listingId),
                  borderRadius: BorderRadius.circular(12),
                  child: Ink(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: context.sw.info(WdColors.cream),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Lihat detail item untuk swap →',
                      style: WdText.small.copyWith(
                        fontWeight: FontWeight.w700,
                        color: WdColors.plum,
                      ),
                    ),
                  ),
                ),
              ),
      ),
      if (swap.isOwner && swap.status == SwapStatus.pending)
        _Callout(
          background: SrColors.calloutInfo,
          iconColor: WdColors.navy,
          iconSize: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${other.displayName} sudah menyetujui pakaian yang ia tawarkan.',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: WdColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Persetujuanmu akan melengkapi kesepakatan kedua pihak. Untuk mengatur pertukaran, nomor telepon akan tersedia setelah kamu menyetujui request ini.',
              ),
            ],
          ),
        ),
      if (swap.status == SwapStatus.awaiting) _contactCallout(swap),
      if (swap.canRespond)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _RoundedAction(
                label: _busy == 'reject' ? 'Memproses…' : 'Tolak swap',
                foreground: WdColors.berry,
                border: WdColors.berry,
                onTap: _busy == null ? () => _respond(swap, 'reject') : null,
              ),
              const SizedBox(width: 8),
              _RoundedAction(
                label: _busy == 'accept' ? 'Memproses…' : 'Setujui swap',
                icon: _busy == 'accept' ? null : Icons.check_rounded,
                background: SrColors.accept,
                foreground: WdColors.white,
                onTap: _busy == null ? () => _respond(swap, 'accept') : null,
              ),
            ],
          ),
        ),
    ];
    return SwapPanel(child: _spaced(children, 16));
  }

  Widget _contactCallout(SwapRequest swap) {
    final other = swap.other;
    final me = swap.me;
    return _Callout(
      background: SrColors.note,
      iconColor: WdColors.plum,
      iconSize: 16,
      textColor: WdColors.navy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Hubungi '),
                TextSpan(
                  text: other.displayName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: WdColors.plum,
                  ),
                ),
                const TextSpan(
                  text: ' untuk mengatur waktu dan tempat pertukaran.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kontak untuk pertukaran',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: WdColors.navy,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('${other.displayName}: '),
                    if (other.phoneNumber.isNotEmpty)
                      _CopyLink(other.phoneNumber)
                    else
                      const Text(
                        'Belum menambahkan nomor telepon.',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    const Text('Kamu: '),
                    if (me.phoneNumber.isNotEmpty)
                      _CopyLink(me.phoneNumber)
                    else ...[
                      const Text(
                        'Nomor telepon belum diisi.',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      InkWell(
                        onTap: () async {
                          final message = await openAccountSettings(context);
                          if (message != null && mounted) {
                            // ignore: unnecessary_this
                            showWardrobeToast(this.context, message);
                            _load();
                          }
                        },
                        child: const Text(
                          'Lengkapi profil',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: WdColors.plum,
                            decoration: TextDecoration.underline,
                            decorationColor: WdColors.plum,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (other.phoneNumber.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Minta ${other.displayName} melengkapi nomor telepon di profilnya agar kamu bisa menghubunginya.',
              style: const TextStyle(color: WdColors.slate),
            ),
          ],
          if (other.email.isNotEmpty) ...[
            const SizedBox(height: 4),
            Wrap(children: [const Text('Email: '), _CopyLink(other.email)]),
          ],
        ],
      ),
    );
  }

  Widget _confirmPanel(SwapRequest swap) {
    final other = swap.other;
    final awaiting = swap.status == SwapStatus.awaiting;
    final busy = _busy == 'confirm';
    final valueBox = BoxDecoration(
      color: context.sw.surface(WdColors.white),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: context.sw.border(SrColors.border)),
    );
    final otherValue = confirmationLabel(swap.otherConfirmation);
    final myValue = confirmationLabel(swap.myConfirmation);
    return SwapPanel(
      child: _spaced([
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Konfirmasi Penyelesaian', style: _heading),
            Text.rich(
              const TextSpan(
                children: [
                  TextSpan(text: 'Swap selesai setelah kalian berdua memilih '),
                  TextSpan(
                    text: 'Selesai swap',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: '. Kalau salah satu dari kalian memilih '),
                  TextSpan(
                    text: 'Batalkan swap',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: ', pertukaran langsung dibatalkan.'),
                ],
              ),
              style: WdText.small,
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.sw.info(SrColors.confirmBox),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  SwapAvatar(party: swap.me, size: AvatarSize.sm),
                  const SizedBox(width: 8),
                  if (awaiting) ...[
                    Expanded(
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: valueBox.copyWith(
                          border: Border.all(color: WdColors.navyAlpha(0.15)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _choice,
                            isExpanded: true,
                            isDense: true,
                            style: WdText.small.copyWith(color: WdColors.navy),
                            items: [
                              const DropdownMenuItem(
                                value: '',
                                child: Text('Pilih opsi'),
                              ),
                              for (final entry in SwapConfirm.choices.entries)
                                DropdownMenuItem(
                                  value: entry.key,
                                  child: Text(entry.value),
                                ),
                            ],
                            onChanged: busy
                                ? null
                                : (value) =>
                                      setState(() => _choice = value ?? ''),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    HoloButton(
                      label: busy ? 'Memproses…' : 'Simpan',
                      height: 36,
                      onPressed: busy ? null : () => _confirm(swap),
                    ),
                  ] else
                    Expanded(
                      child: Container(
                        height: 36,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: valueBox,
                        child: Text(
                          'Kamu: ${myValue.isEmpty ? '–' : myValue}',
                          style: WdText.small.copyWith(color: WdColors.navy),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 36,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: valueBox,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '@${other.username}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: WdColors.plum,
                              ),
                            ),
                            const TextSpan(text: ': '),
                            otherValue.isEmpty
                                ? const TextSpan(
                                    text: 'menunggu pilihan…',
                                    style: TextStyle(color: WdColors.slate),
                                  )
                                : TextSpan(text: otherValue),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: WdText.small.copyWith(color: WdColors.navy),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SwapAvatar(party: other, size: AvatarSize.sm),
                ],
              ),
            ],
          ),
        ),
      ], 16),
    );
  }

  static Widget _spaced(List<Widget> children, double gap) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) SizedBox(height: gap),
        children[i],
      ],
    ],
  );
}

/// Judul, meta, dan tombol Hapus/Edit di atas detail (.sr-detail__head).
class _Head extends StatelessWidget {
  const _Head({
    required this.swap,
    required this.busy,
    required this.onDelete,
    required this.onEdit,
  });

  final SwapRequest swap;
  final bool busy;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final other = swap.other;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: swap.isRequester ? 'Request kepada ' : 'Request dari ',
              ),
              TextSpan(text: other.displayName),
            ],
          ),
          style: WdText.pageTitle.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '${swap.code} · '),
              TextSpan(
                text: '@${other.username}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: WdColors.plum,
                ),
              ),
              TextSpan(
                text:
                    ' · Dikirim ${formatTanggal(swap.createdAt)}, ${formatWaktu(swap.createdAt)} WIB',
              ),
            ],
          ),
          style: WdText.body,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (swap.canDelete)
              _RoundedAction(
                label: busy ? 'Memproses…' : deleteButtonLabel(swap),
                icon: busy ? null : Icons.delete_outline_rounded,
                background: WdColors.berry,
                foreground: WdColors.white,
                onTap: busy ? null : onDelete,
              )
            else
              const Tooltip(
                message: 'Menunggu kedua pihak menyelesaikan atau menyetujui pembatalan',
                child: _RoundedAction(
                  label: 'Hapus swap request',
                  background: SrColors.disabled,
                  foreground: WdColors.slate,
                  weight: FontWeight.w600,
                  onTap: null,
                ),
              ),
            if (swap.canEdit)
              _RoundedAction(
                label: 'Edit',
                icon: Icons.edit_outlined,
                background: WdColors.white,
                foreground: WdColors.navy,
                border: WdColors.navyAlpha(0.15),
                weight: FontWeight.w600,
                onTap: onEdit,
              ),
          ],
        ),
      ],
    );
  }
}

/// Tombol aksi bersudut 16px (.sr-action / .sr-respond__...).
class _RoundedAction extends StatelessWidget {
  const _RoundedAction({
    required this.label,
    required this.onTap,
    this.icon,
    this.background,
    this.foreground = WdColors.navy,
    this.border,
    this.weight = FontWeight.w700,
  });

  final String label;
  final IconData? icon;
  final Color? background;
  final Color foreground;
  final Color? border;
  final FontWeight weight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
            border: border == null ? null : Border.all(color: border!),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: WdText.button.copyWith(
                  fontWeight: weight,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak callout dengan ikon info (.sr-callout).
class _Callout extends StatelessWidget {
  const _Callout({
    required this.child,
    required this.background,
    required this.iconColor,
    required this.iconSize,
    this.textColor = WdColors.slate,
  });

  final Widget child;
  final Color background;
  final Color iconColor;
  final double iconSize;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // .sr-callout--info & --contact di tema pink: #FCE9ED.
        color: context.sw.info(background),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoCircleIcon(size: iconSize, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: DefaultTextStyle(
              style: WdText.small.copyWith(height: 1.625, color: textColor),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// Nomor telepon / email: ketuk untuk menyalin (pengganti link tel:/mailto:).
class _CopyLink extends StatelessWidget {
  const _CopyLink(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: value));
        if (context.mounted) showWardrobeToast(context, '$value disalin.');
      },
      child: Text(
        value,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}

/// Kartu satu pihak di Overview Pertukaran (partials/overview_item.html).
class _PartyCard extends StatelessWidget {
  const _PartyCard({
    required this.person,
    required this.item,
    required this.name,
    required this.caption,
  });

  final SwapParty person;
  final SwapItem? item;
  final String name;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final domicile = person.domicile.isNotEmpty
        ? person.domicile
        : 'Domisili belum diisi';
    final image = item?.image ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Row(
            children: [
              SwapAvatar(party: person, size: AvatarSize.lg),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WdText.tiny.copyWith(
                        fontWeight: FontWeight.w600,
                        color: WdColors.navy,
                      ),
                    ),
                    Text(
                      '$domicile · ${person.wardrobeCount} pakaian · ${person.likesCount} suka · ${person.completedSwapCount} pertukaran selesai',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WdText.tiny.copyWith(fontSize: 10, height: 1.625),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: context.sw.photo(WdColors.cream),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: SrColors.border),
            ),
            child: image.isNotEmpty
                ? WardrobeImage(url: image, semanticLabel: name)
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        item != null
                            ? 'Belum ada foto'
                            : 'Pakaian sudah dihapus',
                        textAlign: TextAlign.center,
                        style: WdText.small,
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: WdText.body.copyWith(
            fontSize: 16,
            height: 24 / 16,
            fontWeight: FontWeight.w800,
            color: WdColors.navy,
          ),
        ),
        if (item != null) ...[
          const SizedBox(height: 4),
          Text(
            item!.overviewMeta,
            style: WdText.tiny.copyWith(
              fontWeight: FontWeight.w600,
              height: 1.625,
            ),
          ),
        ],
      ],
    );
  }
}
