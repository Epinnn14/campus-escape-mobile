part of 'collection_screen.dart';

// Tab Kampus: kartu sorotan + perjalanan akademik 4 tahun.

// ---------------------------------------------------------------- Sections

class _HighlightCard extends StatelessWidget {
  final HighlightItem item;
  final Color color;
  const _HighlightCard({required this.item, required this.color});

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border(left: BorderSide(color: color, width: 3)),
            ),
            child: Icon(item.icon, size: 20, color: color),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(item.body, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary, height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JourneyTimeline extends StatefulWidget {
  const _JourneyTimeline();

  @override
  State<_JourneyTimeline> createState() => _JourneyTimelineState();
}

class _JourneyTimelineState extends State<_JourneyTimeline> {
  int _open = 0;

  @override
  Widget build(BuildContext context) {
    const paths = SocsProfile.journey;
    return Column(
      children: [
        for (var i = 0; i < paths.length; i++)
          _JourneyStep(
            path: paths[i],
            isLast: i == paths.length - 1,
            expanded: _open == i,
            onTap: () => setState(() => _open = _open == i ? -1 : i),
          ),
      ],
    );
  }
}

class _JourneyStep extends StatelessWidget {
  final AcademicPath path;
  final bool isLast;
  final bool expanded;
  final VoidCallback onTap;
  const _JourneyStep({required this.path, required this.isLast, required this.expanded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const color = AppColors.success;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Garis waktu + nomor tahun
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: expanded ? color : AppColors.surfaceRaised,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Text(
                    '${path.year}',
                    style: AppTypography.numberSm.copyWith(fontSize: 13, color: expanded ? AppColors.ground : color),
                  ),
                ),
                if (!isLast) Expanded(child: Container(width: 2, color: AppColors.outline)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.xs),
              child: SurfaceCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                onTap: onTap,
                borderColor: expanded ? color : AppColors.outline,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('TAHUN KE-${path.year}', style: AppTypography.labelSection.copyWith(fontSize: 10)),
                              Text(path.title, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                        Icon(expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: AppColors.textMuted),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(path.summary, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    if (expanded) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Container(height: 1, color: AppColors.outlineSubtle),
                      const SizedBox(height: AppSpacing.xs),
                      Text(path.detail, style: AppTypography.bodySm.copyWith(height: 1.45)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
