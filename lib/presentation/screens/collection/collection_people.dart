part of 'collection_screen.dart';

// Tab Kampus: dosen (tile + sheet profil), chip logo, baris sumber & kartu link.

class _LecturerTile extends StatelessWidget {
  final Lecturer lecturer;
  final VoidCallback? onTap;
  const _LecturerTile({required this.lecturer, this.onTap});

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      onTap: onTap,
      child: Row(
        children: [
          lecturer.photo == null
              ? InitialsAvatar(initials: lecturer.initials, size: 52)
              : Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.outline),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: CampusImage(asset: lecturer.photo!, fit: BoxFit.cover, cacheWidth: 160),
                ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lecturer.name, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700)),
                Text(lecturer.role, style: AppTypography.caption),
              ],
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

/// Pop-up dosen (bottom sheet, gaya sama dengan fakta & ruangan): foto besar,
/// nama, jabatan, program, dan link profil resmi. Tidak ada biodata karangan —
/// hanya data dari halaman People CSSE.
class _LecturerSheet extends StatelessWidget {
  final Lecturer lecturer;
  const _LecturerSheet({required this.lecturer});

  static const _sourceUrl = 'https://binus.ac.id/bekasi/csse/';

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final width = MediaQuery.sizeOf(context).width;
    final photoSize = (width * 0.42).clamp(120.0, 180.0);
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
          Center(
            child: Container(
              width: photoSize,
              height: photoSize,
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.outline),
              ),
              clipBehavior: Clip.antiAlias,
              child: lecturer.photo == null
                  ? Center(child: InitialsAvatar(initials: lecturer.initials, size: photoSize * 0.6))
                  : CampusImage(asset: lecturer.photo!, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const AppPill(label: 'DOSEN CSSE', foreground: AppColors.bonusAI),
          const SizedBox(height: AppSpacing.xs),
          Text(lecturer.name, style: AppTypography.headlineMd),
          const SizedBox(height: AppSpacing.xxs),
          Text(lecturer.role, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Program Computer Science – Software Engineering, School of Computer Science BINUS @Bekasi. '
            'Kalau ketemu saat kunjungan, tanya langsung soal mata kuliah, proyek, dan karier di bidangnya.',
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.md),
          const _LinkCard(label: 'Profil dosen di binus.ac.id (People)', url: _sourceUrl),
          const SizedBox(height: AppSpacing.md),
          SecondaryButton(label: 'Tutup', onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

class _LogoChip extends StatelessWidget {
  final String asset;
  const _LogoChip({required this.asset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.outline),
      ),
      child: CampusImage(asset: asset, fit: BoxFit.contain, cacheWidth: 120),
    );
  }
}

class _SourceRow extends StatelessWidget {
  final SourceLink link;
  const _SourceRow({required this.link});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: () => openLink(context, link.url),
        borderRadius: BorderRadius.circular(AppRadius.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.link_rounded, size: 14, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(link.label, style: AppTypography.captionXs.copyWith(color: AppColors.textSecondary)),
                  Text(link.url, style: AppTypography.captionXs, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Icon(Icons.open_in_new_rounded, size: 14, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}

/// Kartu link: tap → langsung buka di browser (fallback: salin ke clipboard).
class _LinkCard extends StatelessWidget {
  final String label;
  final String url;
  const _LinkCard({required this.label, required this.url});

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      color: AppColors.surfaceDim,
      borderColor: AppColors.outlineSubtle,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 10),
      onTap: () => openLink(context, url),
      child: Row(
        children: [
          const Icon(Icons.link_rounded, size: 16, color: AppColors.textMuted),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(label, style: AppTypography.captionXs, maxLines: 1, overflow: TextOverflow.ellipsis)),
          Text('Buka', style: AppTypography.captionXs.copyWith(color: AppColors.accent, fontWeight: FontWeight.w700)),
          const SizedBox(width: 4),
          const Icon(Icons.open_in_new_rounded, size: 14, color: AppColors.accent),
        ],
      ),
    );
  }
}
