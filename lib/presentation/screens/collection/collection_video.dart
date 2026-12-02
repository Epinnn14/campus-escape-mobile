part of 'collection_screen.dart';

// Tab Kampus: video profil SoCS (tap = pause, tap 2x = lompat 5 detik, mute).

// ---------------------------------------------------------------- Video

/// Video profil SoCS dari asset. Poster dulu (hemat memori), video baru
/// dimuat saat tombol play ditekan. Tap area video untuk play/pause.
class _VideoCard extends StatefulWidget {
  const _VideoCard();

  @override
  State<_VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<_VideoCard> {
  VideoPlayerController? _ctrl;
  bool _loading = false;
  bool _muted = false;
  String? _error;

  /// Umpan balik singkat saat double-tap ("+5 dtk" / "-5 dtk").
  String? _skipHint;
  bool _skipForward = true;
  Timer? _skipHintTimer;

  static const _skipStep = Duration(seconds: 5);

  Future<void> _start() async {
    if (_ctrl != null || _loading) return;
    setState(() => _loading = true);
    final c = VideoPlayerController.asset(SocsProfile.videoAsset);
    try {
      await c.initialize();
      await c.setVolume(1.0);
      await c.play();
      if (!mounted) {
        c.dispose();
        return;
      }
      setState(() {
        _ctrl = c;
        _loading = false;
      });
    } catch (e) {
      c.dispose();
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Video belum bisa diputar di perangkat ini.';
        });
      }
    }
  }

  /// Tap sekali: pause / lanjut.
  void _toggle() {
    final c = _ctrl;
    if (c == null) return;
    c.value.isPlaying ? c.pause() : c.play();
  }

  /// Double-tap: sisi kanan maju 5 detik, sisi kiri mundur 5 detik.
  Future<void> _doubleTap(TapDownDetails d, double width) async {
    final c = _ctrl;
    if (c == null || !c.value.isInitialized) return;
    final forward = d.localPosition.dx >= width / 2;
    var target = c.value.position + (forward ? _skipStep : -_skipStep);
    if (target < Duration.zero) target = Duration.zero;
    if (target > c.value.duration) target = c.value.duration;
    await c.seekTo(target);
    if (!mounted) return;
    _skipHintTimer?.cancel();
    setState(() {
      _skipForward = forward;
      _skipHint = forward ? '+5 dtk' : '-5 dtk';
    });
    _skipHintTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _skipHint = null);
    });
  }

  void _toggleMute() {
    final c = _ctrl;
    if (c == null) return;
    setState(() => _muted = !_muted);
    c.setVolume(_muted ? 0 : 1);
  }

  @override
  void dispose() {
    _skipHintTimer?.cancel();
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _ctrl;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: c != null && c.value.isInitialized ? c.value.aspectRatio : 16 / 9,
            child: c == null ? _poster() : _player(c),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(SocsProfile.videoTitle, style: AppTypography.titleMd),
                const SizedBox(height: 2),
                Text(
                  c == null
                      ? SocsProfile.videoCaption
                      : 'Tap untuk pause · tap 2× kanan/kiri untuk maju/mundur 5 detik',
                  style: AppTypography.captionXs,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Sebelum diputar: poster + tombol play (video baru dimuat saat ditekan).
  Widget _poster() {
    return InkWell(
      onTap: _loading ? null : _start,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CampusImage(asset: SocsProfile.videoPoster),
          Container(color: AppColors.ground.withValues(alpha: 0.35)),
          Center(
            child: _loading
                ? const SizedBox(width: 36, height: 36, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.accent))
                : Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                    child: const Icon(Icons.play_arrow_rounded, size: 40, color: AppColors.onAccent),
                  ),
          ),
          if (_error != null)
            Positioned(
              left: AppSpacing.sm,
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: StatusBanner(kind: BannerKind.warning, text: _error!),
            ),
        ],
      ),
    );
  }

  /// Saat diputar: video + lapisan gesture di atasnya (tap = pause, double-tap
  /// = ±5 detik), progress tipis di tepi bawah, tombol mute di pojok.
  Widget _player(VideoPlayerController c) {
    return LayoutBuilder(
      builder: (context, box) => Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayer(c),
          // Lapisan gesture memakai behavior.opaque supaya sentuhan tertangkap
          // walau di atas elemen video (penting di web).
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggle,
            onDoubleTapDown: (d) => _doubleTap(d, box.maxWidth),
            child: const SizedBox.expand(),
          ),
          // Hanya overlay pause + progress yang ikut tiap update posisi video;
          // kartu lainnya tidak di-rebuild.
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: c,
            builder: (_, v, __) {
              final progress = v.duration.inMilliseconds == 0
                  ? 0.0
                  : (v.position.inMilliseconds / v.duration.inMilliseconds).clamp(0.0, 1.0);
              return IgnorePointer(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (!v.isPlaying)
                      Container(
                        color: AppColors.ground.withValues(alpha: 0.35),
                        alignment: Alignment.center,
                        child: const Icon(Icons.play_arrow_rounded, size: 56, color: AppColors.textPrimary),
                      ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 3,
                        backgroundColor: AppColors.ground.withValues(alpha: 0.5),
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (_skipHint != null)
            IgnorePointer(
              child: Align(
                alignment: _skipForward ? const Alignment(0.55, 0) : const Alignment(-0.55, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.ground.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_skipForward ? Icons.forward_5_rounded : Icons.replay_5_rounded, size: 22, color: AppColors.textPrimary),
                      const SizedBox(width: 6),
                      Text(_skipHint!, style: AppTypography.captionXs.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            right: AppSpacing.xs,
            bottom: AppSpacing.sm,
            child: Material(
              color: AppColors.ground.withValues(alpha: 0.65),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _toggleMute,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    size: 22,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
