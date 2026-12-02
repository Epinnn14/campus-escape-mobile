part of 'collection_screen.dart';

// Tab Kampus: fakta singkat bergulir + sheet detail, dan penampil foto layar penuh.

// ---------------------------------------------------------------- Fakta bergulir

/// Daftar info yang bergulir ke atas otomatis (loop tanpa henti). Pengguna
/// tetap bisa menggeser manual; auto-roll berhenti sementara saat disentuh.
class _RollingFacts extends StatefulWidget {
  final void Function(SocsFact) onTap;
  const _RollingFacts({required this.onTap});

  @override
  State<_RollingFacts> createState() => _RollingFactsState();
}

class _RollingFactsState extends State<_RollingFacts> {
  static const int _base = 100000;
  static const _facts = SocsFactCatalog.all;
  PageController? _ctrl;
  double _fraction = 0.34;
  Timer? _timer;

  PageController _controllerFor(double height) {
    final fraction = (92 / height).clamp(0.25, 0.5);
    if (_ctrl == null || (fraction - _fraction).abs() > 0.01) {
      final old = _ctrl;
      if (old != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      }
      _fraction = fraction;
      _ctrl = PageController(initialPage: _base, viewportFraction: fraction);
    }
    return _ctrl!;
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 3200), (_) {
      final ctrl = _ctrl;
      if (!mounted || ctrl == null || !ctrl.hasClients) return;
      ctrl.nextPage(duration: const Duration(milliseconds: 600), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final ctrl = _controllerFor(c.maxHeight.isFinite && c.maxHeight > 0 ? c.maxHeight : 300);
      return Listener(
        onPointerDown: (_) => _timer?.cancel(),
        onPointerUp: (_) => _start(),
        onPointerCancel: (_) => _start(),
        child: ShaderMask(
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
            stops: [0.0, 0.08, 0.92, 1.0],
          ).createShader(rect),
          blendMode: BlendMode.dstIn,
          child: PageView.builder(
            controller: ctrl,
            scrollDirection: Axis.vertical,
            padEnds: false,
            itemBuilder: (context, i) {
              final fact = _facts[i % _facts.length];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: _FactTile(fact: fact, onTap: () => widget.onTap(fact)),
              );
            },
          ),
        ),
      );
    });
  }
}

class _FactTile extends StatelessWidget {
  final SocsFact fact;
  final VoidCallback onTap;
  const _FactTile({required this.fact, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(fact.category);
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      radius: AppRadius.md,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border(left: BorderSide(color: color, width: 3)),
            ),
            child: Icon(fact.icon, size: 20, color: color),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fact.title, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
                Text(fact.category.label, style: AppTypography.caption),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

class _FactSheet extends StatelessWidget {
  final SocsFact fact;
  const _FactSheet({required this.fact});

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(fact.category);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.screenH, AppSpacing.md, AppSpacing.screenH, AppSpacing.xl + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppColors.outline, borderRadius: BorderRadius.circular(AppRadius.pill)),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Icon(fact.icon, size: 26, color: color),
              const SizedBox(width: AppSpacing.xs),
              AppPill(label: fact.category.label, foreground: color),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(fact.title, style: AppTypography.headlineMd),
          const SizedBox(height: AppSpacing.xs),
          Text(fact.body, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.md),
          _LinkCard(label: fact.sourceUrl, url: fact.sourceUrl),
          const SizedBox(height: AppSpacing.md),
          SecondaryButton(label: 'Tutup', onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Foto

class _PhotoViewer extends StatefulWidget {
  final int initialIndex;
  const _PhotoViewer({required this.initialIndex});

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final PageController _ctrl = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const photos = CampusPhotos.all;
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
              child: PageView.builder(
                controller: _ctrl,
                itemCount: photos.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => CampusImage(asset: photos[i].asset),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(photos[_index].title, style: AppTypography.headlineSm)),
                    Text('${_index + 1}/${photos.length}', style: AppTypography.captionXs),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(photos[_index].caption, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    AppIconButton(
                      icon: Icons.chevron_left_rounded,
                      semanticLabel: 'Foto sebelumnya',
                      onPressed: _index == 0
                          ? null
                          : () => _ctrl.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    AppIconButton(
                      icon: Icons.chevron_right_rounded,
                      semanticLabel: 'Foto berikutnya',
                      onPressed: _index == photos.length - 1
                          ? null
                          : () => _ctrl.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                    ),
                    const Spacer(),
                    TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Tutup')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
