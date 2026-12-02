import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/open_link.dart';
import '../../../data/models/socs_fact.dart';
import '../../../data/models/socs_profile.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/photo_carousel.dart';

part 'collection_video.dart';
part 'collection_program.dart';
part 'collection_people.dart';
part 'collection_facts.dart';

/// "Kenali BINUS @Bekasi" — halaman profil kampus & program CSSE.
/// Semua terbuka sejak awal. Urutan: video profil SoCS + tentang → kenapa
/// CSSE → perjalanan akademik 4 tahun → fasilitas (foto berputar) → dosen →
/// HIMTI & komunitas → fakta singkat (bergulir) → sumber.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final photoHeight = ((width - AppSpacing.screenH * 2) * 0.58).clamp(180.0, 270.0);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screenH, AppSpacing.md, AppSpacing.screenH, AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ScreenHeader(
              title: 'Kenali BINUS @Bekasi',
              subtitle: 'School of Computer Science · Computer Science – Software Engineering',
            ),
            const SizedBox(height: AppSpacing.md),

            // ---- 1. Video + tentang SoCS ----
            const _VideoCard(),
            const SizedBox(height: AppSpacing.sm),
            for (final p in SocsProfile.about) ...[
              Text(p, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary, height: 1.5)),
              const SizedBox(height: AppSpacing.xs),
            ],
            const SizedBox(height: AppSpacing.lg),

            // ---- 2. Kenapa CSSE ----
            const SectionLabel('Kenapa Computer Science – Software Engineering?'),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Tempat Computer Science bertemu Software Engineering: membangun software dengan '
              'fondasi ilmiah yang kuat dan praktik rekayasa yang sistematis.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final h in SocsProfile.whyCsse) ...[
              _HighlightCard(item: h, color: AppColors.bonusAI),
              const SizedBox(height: AppSpacing.xs),
            ],
            const SizedBox(height: AppSpacing.lg),

            // ---- 3. Academic journey ----
            const SectionLabel('Perjalanan akademik 4 tahun'),
            const SizedBox(height: AppSpacing.xxs),
            Text('Dari fondasi yang kuat sampai solusi software siap industri. Tap tiap tahun untuk detailnya.',
                style: AppTypography.caption),
            const SizedBox(height: AppSpacing.sm),
            const _JourneyTimeline(),
            const SizedBox(height: AppSpacing.lg),

            // ---- 4. Fasilitas ----
            const SectionLabel('Fasilitas kampus'),
            const SizedBox(height: AppSpacing.xxs),
            Text('Geser atau biarkan berputar. Tap foto untuk melihat lebih besar.', style: AppTypography.caption),
            const SizedBox(height: AppSpacing.sm),
            LoopingPhotoCarousel(
              height: photoHeight,
              viewportFraction: 0.92,
              interval: const Duration(seconds: 5),
              onTap: (i) => _openPhoto(context, i),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ---- 5. Dosen ----
            const SectionLabel('Dosen program CSSE'),
            const SizedBox(height: AppSpacing.xxs),
            Text(SocsProfile.lecturersIntro, style: AppTypography.caption),
            const SizedBox(height: AppSpacing.sm),
            for (final l in SocsProfile.lecturers) ...[
              _LecturerTile(lecturer: l, onTap: () => _openLecturer(context, l)),
              const SizedBox(height: AppSpacing.xs),
            ],
            const SizedBox(height: AppSpacing.lg),

            // ---- 6. HIMTI ----
            const Row(
              children: [
                _LogoChip(asset: BrandLogos.himti),
                SizedBox(width: AppSpacing.xs),
                Expanded(child: SectionLabel('HIMTI & kehidupan mahasiswa')),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(SocsProfile.himtiIntro, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary, height: 1.5)),
            const SizedBox(height: AppSpacing.sm),
            for (final h in SocsProfile.himti) ...[
              _HighlightCard(item: h, color: AppColors.success),
              const SizedBox(height: AppSpacing.xs),
            ],
            const SizedBox(height: AppSpacing.lg),

            // ---- 7. Fakta singkat (rolling) ----
            Row(
              children: [
                const SectionLabel('Fakta singkat'),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text('Bergulir otomatis · tap untuk baca', style: AppTypography.captionXs,
                      maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.right),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: 290,
              child: _RollingFacts(onTap: (f) => _openFact(context, f)),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ---- 8. Sumber ----
            const SectionLabel('Sumber'),
            const SizedBox(height: AppSpacing.xs),
            for (final s in SocsProfile.sources) _SourceRow(link: s),
            const SizedBox(height: AppSpacing.xs),
            Text('Diakses 14 Oktober 2026. Video & teks profil: materi resmi SoCS BINUS.', style: AppTypography.captionXs),
          ],
        ),
      ),
    );
  }

  void _openPhoto(BuildContext context, int index) {
    showDialog<void>(context: context, builder: (ctx) => _PhotoViewer(initialIndex: index));
  }

  void _openLecturer(BuildContext context, Lecturer lecturer) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        side: BorderSide(color: AppColors.outline, width: 1.5),
      ),
      builder: (ctx) => _LecturerSheet(lecturer: lecturer),
    );
  }

  void _openFact(BuildContext context, SocsFact fact) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        side: BorderSide(color: AppColors.outline, width: 1.5),
      ),
      builder: (ctx) => _FactSheet(fact: fact),
    );
  }
}

Color categoryColor(FactCategory c) => switch (c) {
      FactCategory.kampus => AppColors.bonusCyber,
      FactCategory.program => AppColors.bonusAI,
      FactCategory.komunitas => AppColors.success,
      FactCategory.kompetisi => AppColors.accent,
    };
