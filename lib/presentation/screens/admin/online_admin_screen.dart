import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../application/providers/online_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/event_info.dart';
import '../../../data/models/player_record.dart';
import '../../../data/models/room_meta.dart';
import '../../../data/models/room_settings.dart';
import '../../../data/remote/event_repository.dart';
import '../../../domain/services/admin_export_service.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import 'admin_widgets.dart';
import 'csv_view_screen.dart';

part 'event_detail_screen.dart';
part 'online_admin_dialogs.dart';

/// Panel admin ONLINE (setelah login username + password):
/// - buat/tutup acara (kode per kunjungan) dan atur ruangan per acara,
/// - pantau peserta real-time dari HP masing-masing,
/// - tetapkan pemenang dari leaderboard (muncul di HP semua peserta),
/// - ekspor CSV (lihat tabel / unduh file) lengkap dengan no HP (hanya admin).
class OnlineAdminScreen extends ConsumerStatefulWidget {
  const OnlineAdminScreen({super.key});

  @override
  ConsumerState<OnlineAdminScreen> createState() => _OnlineAdminScreenState();
}

class _OnlineAdminScreenState extends ConsumerState<OnlineAdminScreen> {
  bool _busy = false;

  EventRepository get _repo => ref.read(eventRepositoryProvider)!;

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _run(Future<void> Function() fn, {String? done}) async {
    if (_busy || !mounted) return;
    setState(() => _busy = true);
    try {
      await fn();
      if (done != null) _toast(done);
    } catch (e) {
      _toast(e is StateError ? e.message : 'Gagal: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createEvent() async {
    final draft = await showDialog<({String name, String code})>(
      context: context,
      builder: (_) => const _CreateEventDialog(),
    );
    if (draft == null) return;
    await _run(() async {
      final username = ref.read(firebaseServiceProvider).adminUsername ?? 'admin';
      final ev = await _repo.adminCreateEvent(code: draft.code, name: draft.name, createdBy: username);
      if (!mounted) return;
      Navigator.of(context).push(EventDetailScreen.route(ev.code));
    }, done: 'Acara dibuat. Bagikan kodenya ke peserta.');
  }

  Future<void> _logout() async {
    await ref.read(firebaseServiceProvider).adminSignOut();
    if (mounted) context.pop();
  }

  /// Tombol back sistem: tetap logout supaya sesi admin tidak tertinggal.
  void _onPopped(bool didPop, Object? result) {
    if (didPop) ref.read(firebaseServiceProvider).adminSignOut();
  }

  // ------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(adminSignedInProvider).valueOrNull ?? false;
    final username = ref.watch(firebaseServiceProvider).adminUsername ?? '-';
    final events = ref.watch(adminEventsProvider);

    return PopScope(
      onPopInvokedWithResult: _onPopped,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Panel Admin'),
              Text('online · $username', style: AppTypography.captionXs),
            ],
          ),
          leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: _logout),
          actions: [
            IconButton(tooltip: 'Logout', icon: const Icon(Icons.logout_rounded), onPressed: _logout),
          ],
        ),
        body: SafeArea(
          top: false,
          child: !signedIn
              ? _SessionEnded(onLogin: () => context.pushReplacement('/admin/login'))
              : events.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => _ErrorBox('Tidak bisa memuat acara: $e'),
                  data: (list) => _buildList(list),
                ),
        ),
      ),
    );
  }

  /// Daftar acara (kunjungan). Tap satu acara → halaman detailnya.
  Widget _buildList(List<EventInfo> events) {
    final active = events.where((e) => e.active).toList();
    final closed = events.where((e) => !e.active).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screenH, AppSpacing.md, AppSpacing.screenH, AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: SectionLabel('Acara (${events.length})')),
              TextButton.icon(
                onPressed: _busy ? null : _createEvent,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Acara baru'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (events.isEmpty)
            SurfaceCard(
              color: AppColors.surfaceDim,
              borderColor: AppColors.outlineSubtle,
              child: Text(
                'Belum ada acara. Buat satu acara per kunjungan sekolah, lalu bagikan kodenya ke peserta.',
                style: AppTypography.caption,
              ),
            ),
          for (final ev in active) ...[
            _EventListTile(event: ev, onTap: () => Navigator.of(context).push(EventDetailScreen.route(ev.code))),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (closed.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            SectionLabel('Sudah ditutup (${closed.length})'),
            const SizedBox(height: AppSpacing.xs),
            for (final ev in closed) ...[
              _EventListTile(event: ev, onTap: () => Navigator.of(context).push(EventDetailScreen.route(ev.code))),
              const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ],
      ),
    );
  }
}

/// Satu baris acara di daftar: kode, nama, status, jumlah peserta, pemenang.
class _EventListTile extends ConsumerWidget {
  final EventInfo event;
  final VoidCallback onTap;
  const _EventListTile({required this.event, required this.onTap});

  String _date(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(adminStatsProvider(event.code)).valueOrNull;
    final winner = event.winner;
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      radius: AppRadius.lg,
      borderColor: event.active ? AppColors.success : AppColors.outline,
      color: event.active ? AppColors.surface : AppColors.surfaceDim,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      event.code,
                      style: AppTypography.numberSm.copyWith(fontSize: 18, color: AppColors.accent, letterSpacing: 3),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    AppPill(
                      label: event.active ? 'AKTIF' : 'DITUTUP',
                      foreground: event.active ? AppColors.success : AppColors.textMuted,
                      border: event.active ? AppColors.success : AppColors.outline,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  event.name,
                  style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${_date(event.createdAt)} · ${stats == null ? '… peserta' : '${stats.total} peserta'}'
                  '${winner == null ? '' : ' · Pemenang: ${winner.name}'}',
                  style: AppTypography.captionXs,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
