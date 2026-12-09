import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/data/prototype_seed_data.dart';
import '../../../core/design_system/components/buttons.dart';
import '../../../core/design_system/components/feedback_widgets.dart';
import '../../../core/design_system/components/illustrations.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/providers/audio_player_provider.dart';

class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(audioPlayerProvider);
    final controller = ref.read(audioPlayerProvider.notifier);

    final downloaded = PrototypeSeedData.episodes
        .where((e) => audio.downloadedEpisodeIds.contains(e.id))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Downloads Offline'),
        actions: [
          if (downloaded.isNotEmpty)
            IconButton(
              tooltip: 'Limpar todos os downloads',
              icon: const Icon(LucideIcons.trash2, color: AppColors.error),
              onPressed: controller.removeAllDownloads,
            ),
        ],
      ),
      body: downloaded.isEmpty
          ? AppEmptyState(
              icon: LucideIcons.downloadCloud,
              title: 'Nenhum episódio baixado',
              message:
                  'Toque no ícone de download na aba Podcasts para ouvir episódios sem internet.',
              actionLabel: 'Explorar podcasts',
              onAction: () {
                context.pop();
                context.go('/podcasts');
              },
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              itemCount: downloaded.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final ep = downloaded[index];
                return Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.borderGray),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 56,
                        height: 56,
                        child: EditorialIllustration(
                          slot: ep.illustration,
                          imageUrl: ep.imageUrl,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ep.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.heading3.copyWith(fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${ep.formattedDuration} • ${ep.fileSizeMb.toStringAsFixed(1)} MB • Offline',
                              style: AppTypography.caption.tabular,
                            ),
                          ],
                        ),
                      ),
                      AppIconButton(
                        icon: LucideIcons.trash2,
                        semanticLabel: 'Excluir download',
                        color: AppColors.textGray,
                        onPressed: () => controller.toggleDownloadEpisode(ep.id),
                      ),
                      AppCircularPlayButton(
                        isPlaying: audio.activeEpisode?.id == ep.id &&
                            audio.isPlaying,
                        size: 40,
                        onPressed: () => controller.playPodcastEpisode(ep),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
