part of 'online_admin_screen.dart';

// Panel admin online: detail satu acara (kode, status, pemenang, peserta live, CSV, atur ruangan).

/// Halaman detail satu acara: kode, tutup/buka, pemenang, statistik,
/// ekspor CSV, peserta live, pengaturan ruangan, hapus.
class EventDetailScreen extends ConsumerStatefulWidget {
  final String code;
  const EventDetailScreen({super.key, required this.code});

  static Route<void> route(String code) => MaterialPageRoute(builder: (_) => EventDetailScreen(code: code));

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailState();
}

class _EventDetailState extends ConsumerState<EventDetailScreen> {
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

  Future<bool> _confirm(String title, String body, {String action = 'Ya', bool danger = false}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: danger ? TextButton.styleFrom(foregroundColor: AppColors.danger) : null,
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<String?> _askText(String title, {String hint = '', String initial = ''}) =>
      showDialog<String>(
        context: context,
        builder: (_) => _TextPromptDialog(title: title, hint: hint, initial: initial),
      );

  Future<void> _toggleActive(EventInfo ev) async {
    if (ev.active &&
        !await _confirm(
          'Tutup acara?',
          'Setelah ditutup, skor peserta tidak bisa masuk lagi (ditolak server). Leaderboard & ekspor tetap bisa dilihat.',
          action: 'Tutup',
        )) {
      return;
    }
    await _run(() => _repo.adminSetActive(ev.code, !ev.active), done: ev.active ? 'Acara ditutup.' : 'Acara dibuka lagi.');
  }

  Future<void> _rename(EventInfo ev) async {
    final name = await _askText('Ganti nama acara', initial: ev.name);
    if (name == null) return;
    await _run(() => _repo.adminRename(ev.code, name));
  }

  Future<void> _deleteEvent(EventInfo ev) async {
    if (!await _confirm(
      'Hapus acara ${ev.code}?',
      'Semua data peserta acara ini dihapus permanen dari server. Ekspor dulu kalau masih dibutuhkan.',
      action: 'Hapus',
      danger: true,
    )) {
      return;
    }
    await _run(() async {
      await _repo.adminDeleteEvent(ev.code);
      if (mounted) Navigator.of(context).pop();
    }, done: 'Acara dihapus.');
  }

  Future<void> _setWinner(EventInfo ev, PlayerRecord p) async {
    if (!await _confirm(
      'Tetapkan pemenang?',
      '${p.name} (${p.school.isEmpty ? '-' : p.school}) · ${p.totalScore} XP.\n\nPengumuman langsung muncul di HP semua peserta.',
      action: 'Tetapkan',
    )) {
      return;
    }
    await _run(
      () => _repo.adminSetWinner(
        ev.code,
        EventWinner(uid: p.sessionId, name: p.name, school: p.school, score: p.totalScore, setAt: DateTime.now()),
      ),
      done: 'Pemenang ditetapkan: ${p.name}.',
    );
  }

  Future<void> _clearWinner(EventInfo ev) async {
    if (!await _confirm('Batalkan pemenang?', 'Banner pemenang di HP peserta akan hilang.', action: 'Batalkan')) return;
    await _run(() => _repo.adminSetWinner(ev.code, null), done: 'Pemenang dibatalkan.');
  }

  Future<void> _deletePlayer(EventInfo ev, PlayerRecord p) async {
    if (!await _confirm('Hapus ${p.name}?', 'Data peserta ini dihapus dari acara (HP-nya tetap bisa main, tapi skornya tidak masuk lagi).',
        action: 'Hapus', danger: true)) {
      return;
    }
    await _run(() => _repo.adminDeletePlayer(ev.code, p.sessionId), done: 'Peserta dihapus.');
  }

  Future<void> _downloadCsv(EventInfo ev) => _run(() async {
        final players = await _repo.adminFetchPlayersForExport(ev.code);
        await AdminExportService.downloadCsv(players, label: ev.code);
      });

  Future<void> _viewCsv(EventInfo ev) => _run(() async {
        final players = await _repo.adminFetchPlayersForExport(ev.code);
        if (!mounted) return;
        // Tidak di-await supaya tombol tidak terkunci selama tabel dibuka.
        Navigator.of(context).push(CsvViewScreen.route(title: '${ev.name} (${ev.code})', players: players));
      });

  Future<void> _deleteAllPlayers(EventInfo ev) async {
    if (ev.active) {
      _toast('Tutup acara dulu sebelum menghapus semua peserta.');
      return;
    }
    if (!await _confirm(
      'Hapus semua peserta ${ev.code}?',
      'Semua akun/data peserta acara ini dihapus permanen dari server (termasuk no HP). '
          'Acara & pengaturannya tetap ada. Unduh CSV dulu kalau masih dibutuhkan.',
      action: 'Hapus semua',
      danger: true,
    )) {
      return;
    }
    await _run(() async {
      final n = await _repo.adminDeleteAllPlayers(ev.code);
      _toast('$n peserta dihapus.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final event = ref.watch(adminEventProvider(widget.code)).valueOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.code, style: const TextStyle(letterSpacing: 3)),
            Text(event?.name ?? 'Acara', style: AppTypography.captionXs, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.of(context).pop()),
      ),
      body: SafeArea(
        top: false,
        child: event == null
            ? Center(child: Text('Acara tidak ditemukan (mungkin sudah dihapus).', style: AppTypography.caption))
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screenH, AppSpacing.md, AppSpacing.screenH, AppSpacing.xxl),
                child: _EventPanel(code: widget.code, host: this),
              ),
      ),
    );
  }
}

/// Isi halaman detail acara (stream acara & peserta hanya untuk acara ini).
class _EventPanel extends ConsumerWidget {
  final String code;
  final _EventDetailState host;
  const _EventPanel({required this.code, required this.host});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(adminEventProvider(code)).valueOrNull;
    if (event == null) return const SizedBox.shrink();
    final players = ref.watch(adminPlayersProvider(code));
    final list = players.valueOrNull ?? const <PlayerRecord>[];
    // Statistik seluruh peserta dari aggregate (daftar live hanya top-100).
    final stats = ref.watch(adminStatsProvider(code)).valueOrNull;
    final total = stats?.total ?? list.length;
    final finished = stats?.finished ?? list.where((p) => p.finished).length;
    final avg = stats?.avgScore ?? (list.isEmpty ? 0 : (list.fold<int>(0, (s, p) => s + p.totalScore) / list.length).round());
    final top = list.isEmpty ? null : list.first;
    final busy = host._busy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ---- Kartu acara ----
        SurfaceCard(
          radius: AppRadius.xl,
          borderColor: event.active ? AppColors.success : AppColors.outline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('KODE ACARA', style: AppTypography.labelSection.copyWith(fontSize: 11)),
                        InkWell(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: event.code));
                            host._toast('Kode ${event.code} disalin.');
                          },
                          child: Text(
                            event.code,
                            style: AppTypography.displayTimer.copyWith(color: AppColors.accent, letterSpacing: 6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppPill(
                    label: event.active ? 'AKTIF' : 'DITUTUP',
                    foreground: event.active ? AppColors.success : AppColors.textMuted,
                    border: event.active ? AppColors.success : AppColors.outline,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(child: Text(event.name, style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w700))),
                  IconButton(
                    tooltip: 'Ganti nama',
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    onPressed: busy ? null : () => host._rename(event),
                  ),
                ],
              ),
              Text(
                'Peserta masukkan kode ini di halaman daftar. Satu kode = satu kunjungan.',
                style: AppTypography.captionXs,
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: event.active ? 'Tutup acara' : 'Buka acara lagi',
                icon: event.active ? Icons.lock_outline_rounded : Icons.lock_open_rounded,
                onPressed: busy ? null : () => host._toggleActive(event),
              ),
              const SizedBox(height: AppSpacing.xs),
              PrimaryButton(
                label: event.hasWinner ? 'Batalkan pemenang' : 'Tetapkan pemenang (juara 1)',
                icon: Icons.emoji_events_outlined,
                onPressed: busy || (top == null && !event.hasWinner)
                    ? null
                    : () => event.hasWinner ? host._clearWinner(event) : host._setWinner(event, top!),
              ),
              if (event.winner != null) ...[
                const SizedBox(height: AppSpacing.sm),
                StatusBanner(
                  text: 'Pemenang: ${event.winner!.name} · ${event.winner!.score} XP',
                  kind: BannerKind.success,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // ---- Ringkasan ----
        Row(
          children: [
            Expanded(child: StatTile(value: '$total', caption: 'Peserta')),
            const SizedBox(width: 10),
            Expanded(child: StatTile(value: '$finished', caption: 'Selesai semua', valueColor: AppColors.success)),
            const SizedBox(width: 10),
            Expanded(child: StatTile(value: '$avg', caption: 'Rata-rata XP', valueColor: AppColors.accent)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // ---- Ekspor ----
        const SectionLabel('Tarik data'),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: 'Lihat CSV',
                icon: Icons.table_chart_outlined,
                onPressed: total == 0 || busy ? null : () => host._viewCsv(event),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: PrimaryButton(
                label: busy ? 'Menyiapkan…' : 'Unduh CSV',
                icon: Icons.download_rounded,
                onPressed: total == 0 || busy ? null : () => host._downloadCsv(event),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // ---- Peserta live ----
        Row(
          children: [
            Expanded(child: SectionLabel(total > list.length ? 'Peserta live (top ${list.length} dari $total)' : 'Peserta live (${list.length})')),
            const Icon(Icons.wifi_tethering_rounded, size: 16, color: AppColors.success),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (players.isLoading && list.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(AppSpacing.md), child: CircularProgressIndicator()))
        else if (list.isEmpty)
          SurfaceCard(
            color: AppColors.surfaceDim,
            borderColor: AppColors.outlineSubtle,
            child: Text('Belum ada peserta yang masuk dengan kode ini.', style: AppTypography.caption),
          )
        else
          for (var i = 0; i < list.length; i++) ...[
            AdminPlayerTile(
              record: list[i],
              isCurrent: event.winner?.uid == list[i].sessionId,
              badge: 'Pemenang',
              onTap: () => showAdminPlayerDetail(
                context,
                list[i],
                extraActions: Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Hapus',
                        icon: Icons.delete_outline_rounded,
                        onPressed: () {
                          Navigator.of(context).pop();
                          host._deletePlayer(event, list[i]);
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Jadikan pemenang',
                        icon: Icons.emoji_events_outlined,
                        onPressed: () {
                          Navigator.of(context).pop();
                          host._setWinner(event, list[i]);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        const SizedBox(height: AppSpacing.lg),

        // ---- Pengaturan ruangan per acara ----
        SectionLabel('Atur ruangan acara ini (${event.roomSettings.active.length} aktif)'),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Berlaku real-time ke semua HP peserta acara ini. Minimal satu ruang utama harus aktif.',
          style: AppTypography.captionXs,
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final meta in RoomCatalog.all) ...[
          AdminRoomSettingTile(
            meta: meta,
            enabled: event.roomSettings.isEnabled(meta.id),
            xp: event.roomSettings.xpOf(meta),
            onToggle: (v) => host._run(() => host._repo.adminSetRoomSettings(code, _toggled(event.roomSettings, meta, v))),
            onXp: (v) => host._run(() => host._repo.adminSetRoomSettings(code, _withXp(event.roomSettings, meta, v))),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: busy ? null : () => host._run(() => host._repo.adminSetRoomSettings(code, const RoomSettings())),
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const Text('Kembalikan default'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // ---- Bahaya ----
        const SectionLabel('Data'),
        const SizedBox(height: AppSpacing.xs),
        AdminActionRow(
          icon: Icons.group_remove_outlined,
          title: 'Hapus semua peserta acara ini',
          subtitle: event.active
              ? 'Tutup acara dulu — baru bisa dihapus'
              : 'Semua akun peserta dihapus permanen; acara tetap ada',
          danger: !event.active,
          onTap: () => host._deleteAllPlayers(event),
        ),
        AdminActionRow(
          icon: Icons.delete_forever_outlined,
          title: 'Hapus acara ini',
          subtitle: 'Beserta semua peserta — permanen, unduh CSV dulu',
          danger: true,
          onTap: () => host._deleteEvent(event),
        ),
      ],
    );
  }

  static RoomSettings _toggled(RoomSettings s, RoomMeta meta, bool enabled) {
    final next = {...s.disabled};
    if (enabled) {
      next.remove(meta.id);
    } else {
      final remainingCore = RoomCatalog.core.where((m) => m.id != meta.id && !next.contains(m.id));
      if (remainingCore.isEmpty && !meta.isBonus) return s;
      next.add(meta.id);
    }
    return s.copyWith(disabled: next);
  }

  static RoomSettings _withXp(RoomSettings s, RoomMeta meta, int xp) {
    final clamped = xp.clamp(RoomSettings.minXp, RoomSettings.maxXp);
    final next = {...s.xpOverride};
    if (clamped == meta.xpReward) {
      next.remove(meta.id);
    } else {
      next[meta.id] = clamped;
    }
    return s.copyWith(xpOverride: next);
  }
}
