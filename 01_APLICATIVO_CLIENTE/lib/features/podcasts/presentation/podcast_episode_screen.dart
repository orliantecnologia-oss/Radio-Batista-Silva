import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/data/prototype_seed_data.dart';
import '../../../core/design_system/components/buttons.dart';
import '../../../core/design_system/components/illustrations.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/domain/models.dart';
import '../../../core/providers/audio_player_provider.dart';

/// Detailed Podcast Episode Player Screen (PRD 7.6 & 9.6).
class PodcastEpisodeScreen extends ConsumerWidget {
  const PodcastEpisodeScreen({super.key, required this.episodeId});

  final String episodeId;

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final episode = PrototypeSeedData.episodes.firstWhere(
      (e) => e.id == episodeId,
      orElse: () => PrototypeSeedData.episodes.first,
    );

    final audio = ref.watch(audioPlayerProvider);
    final controller = ref.read(audioPlayerProvider.notifier);

    final isCurrent = audio.sourceType == AudioSourceType.podcastEpisode &&
        audio.activeEpisode?.id == episode.id;
    final isPlaying = isCurrent && audio.isPlaying;
    final position = isCurrent ? audio.position : Duration.zero;
    final total = episode.totalDuration;
    final progress = total.inSeconds > 0
        ? (position.inSeconds / total.inSeconds).clamp(0.0, 1.0)
        : 0.0;

    final isDownloaded = audio.downloadedEpisodeIds.contains(episode.id);
    final isDownloading = audio.downloadingEpisodeIds.contains(episode.id);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
        title: Text(episode.programName, style: AppTypography.heading3),
        actions: [
          IconButton(
            tooltip: 'Compartilhar episódio',
            icon: const Icon(LucideIcons.share2),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Link copiado: ${episode.title}'),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 280),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.xxl),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.16),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: EditorialIllustration(
                  slot: episode.illustration,
                  imageUrl: episode.imageUrl,
                  borderRadius: BorderRadius.circular(AppRadius.xxl),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (isDownloaded)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  'Disponível offline',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            Text(
              episode.title,
              textAlign: TextAlign.center,
              style: AppTypography.heading1.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 6),
            Text(
              '${episode.host} • ${episode.publishedDate}',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),

            // Progress Slider
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.primaryBlue,
                inactiveTrackColor: AppColors.borderGray,
                thumbColor: AppColors.primaryBlue,
                trackHeight: 4,
              ),
              child: Slider(
                value: progress,
                onChanged: (v) {
                  if (!isCurrent) controller.playPodcastEpisode(episode);
                  final target =
                      Duration(seconds: (total.inSeconds * v).round());
                  controller.seekTo(target);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(position),
                    style: AppTypography.caption.tabular,
                  ),
                  Text(
                    _formatDuration(total - position),
                    style: AppTypography.caption.tabular,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Controls Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                AppPressable(
                  semanticLabel: 'Alterar velocidade',
                  onTap: controller.cyclePlaybackSpeed,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBackground,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '${audio.playbackSpeed}x',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w700,
                      ).tabular,
                    ),
                  ),
                ),
                AppIconButton(
                  icon: LucideIcons.rotateCcw,
                  semanticLabel: 'Retroceder 15 segundos',
                  onPressed: () =>
                      controller.seekBy(const Duration(seconds: -15)),
                ),
                AppCircularPlayButton(
                  isPlaying: isPlaying,
                  size: 68,
                  onPressed: () {
                    if (isCurrent) {
                      controller.togglePlayPause();
                    } else {
                      controller.playPodcastEpisode(episode);
                    }
                  },
                ),
                AppIconButton(
                  icon: LucideIcons.rotateCw,
                  semanticLabel: 'Avançar 15 segundos',
                  onPressed: () =>
                      controller.seekBy(const Duration(seconds: 15)),
                ),
                AppIconButton(
                  icon: isDownloaded
                      ? LucideIcons.circleCheck
                      : LucideIcons.download,
                  color: isDownloaded ? AppColors.success : AppColors.primaryBlue,
                  semanticLabel: isDownloaded
                      ? 'Remover dos downloads'
                      : 'Baixar episódio',
                  onPressed: isDownloading
                      ? () {}
                      : () => controller.toggleDownloadEpisode(episode.id),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            Align(
              alignment: Alignment.centerLeft,
              child: Text('Sobre o episódio', style: AppTypography.heading3),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              episode.description,
              style: AppTypography.body.copyWith(color: AppColors.textGray),
            ),
          ],
        ),
      ),
    );
  }
}
