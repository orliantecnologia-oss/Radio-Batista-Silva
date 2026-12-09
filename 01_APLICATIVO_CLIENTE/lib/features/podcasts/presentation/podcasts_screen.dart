import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/data/prototype_seed_data.dart';
import '../../../core/design_system/components/buttons.dart';
import '../../../core/design_system/components/feedback_widgets.dart';
import '../../../core/design_system/components/illustrations.dart';
import '../../../core/design_system/components/inputs.dart';
import '../../../core/design_system/components/navigation_widgets.dart';
import '../../../core/design_system/components/player_widgets.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/domain/models.dart';
import '../../../core/providers/audio_player_provider.dart';

/// TELA 05 — PODCASTS
/// Faithful to reference: Podcasts header + search icon, search input,
/// category chips, featured dark-navy CONVERSA BOA card, Episódios recentes list.
class PodcastsScreen extends ConsumerStatefulWidget {
  const PodcastsScreen({super.key});

  @override
  ConsumerState<PodcastsScreen> createState() => _PodcastsScreenState();
}

class _PodcastsScreenState extends ConsumerState<PodcastsScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _selectedCategory = 'Todos';
  String _query = '';
  bool _showAllEpisodes = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioPlayerProvider);
    final controller = ref.read(audioPlayerProvider.notifier);

    final featured = PrototypeSeedData.episodes.firstWhere(
      (e) => e.isFeatured,
      orElse: () => PrototypeSeedData.episodes.first,
    );

    final filtered = PrototypeSeedData.episodes.where((ep) {
      final matchesCategory =
          _selectedCategory == 'Todos' || ep.category == _selectedCategory;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          ep.title.toLowerCase().contains(q) ||
          ep.programName.toLowerCase().contains(q) ||
          ep.description.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    final visibleEpisodes =
        (_showAllEpisodes || _query.isNotEmpty || _selectedCategory != 'Todos')
            ? filtered
            : filtered.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Podcasts',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.heading1,
                    ),
                  ),
                  AppIconButton(
                    icon: LucideIcons.search,
                    semanticLabel: 'Buscar podcasts',
                    color: AppColors.navy,
                    onPressed: () => _searchFocusNode.requestFocus(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // 2. Search Input
              Focus(
                focusNode: _searchFocusNode,
                child: AppSearchInput(
                  controller: _searchController,
                  hintText: 'Buscar programas e episódios',
                  onChanged: (value) => setState(() => _query = value),
                  onClear: () => setState(() => _query = ''),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // 3. Category Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: PrototypeSeedData.podcastCategories.map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: CategoryChip(
                        label: cat,
                        selected: _selectedCategory == cat,
                        onTap: () => setState(() => _selectedCategory = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // 4. Featured Card: CONVERSA BOA
              _FeaturedPodcastCard(
                episode: featured,
                onPlayNow: () => controller.playPodcastEpisode(featured),
                onTap: () => context.push('/podcast/${featured.id}'),
              ),
              const SizedBox(height: AppSpacing.sectionGap),

              // 5. Episódios recentes
              AppSectionHeader(
                title: 'Episódios recentes',
                actionLabel: _showAllEpisodes ? 'Ver menos' : 'Ver todos',
                onActionTap: () =>
                    setState(() => _showAllEpisodes = !_showAllEpisodes),
              ),
              const SizedBox(height: AppSpacing.sm),

              if (visibleEpisodes.isEmpty)
                AppEmptyState(
                  icon: LucideIcons.headphones,
                  title: 'Nenhum episódio encontrado',
                  message:
                      'Tente buscar outro termo ou selecione a categoria Todos.',
                  actionLabel: 'Limpar filtros',
                  onAction: () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                      _selectedCategory = 'Todos';
                    });
                  },
                )
              else
                ...visibleEpisodes.map((ep) {
                  final isCurrent =
                      audio.sourceType == AudioSourceType.podcastEpisode &&
                          audio.activeEpisode?.id == ep.id;
                  final isPlaying = isCurrent && audio.isPlaying;
                  final isDownloaded =
                      audio.downloadedEpisodeIds.contains(ep.id);
                  final isDownloading =
                      audio.downloadingEpisodeIds.contains(ep.id);

                  return _EpisodeListTile(
                    episode: ep,
                    isPlaying: isPlaying,
                    isDownloaded: isDownloaded,
                    isDownloading: isDownloading,
                    onTap: () => context.push('/podcast/${ep.id}'),
                    onDownloadTap: () => controller.toggleDownloadEpisode(ep.id),
                    onPlayTap: () {
                      if (isCurrent) {
                        controller.togglePlayPause();
                      } else {
                        controller.playPodcastEpisode(ep);
                      }
                    },
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedPodcastCard extends StatelessWidget {
  const _FeaturedPodcastCard({
    required this.episode,
    required this.onPlayNow,
    required this.onTap,
  });

  final PodcastEpisode episode;
  final VoidCallback onPlayNow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 152),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.navy, AppColors.deepBlue],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              const Positioned(
                left: -10,
                top: 0,
                bottom: 0,
                width: 150,
                child: EditorialIllustration(
                  slot: IllustrationSlotType.studioMicrophone,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.transparent,
                        AppColors.navy.withValues(alpha: 0.85),
                        AppColors.navy,
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    const SizedBox(width: 68),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'CONVERSA\nBOA',
                              style: AppTypography.heading1.copyWith(
                                color: AppColors.white,
                                fontSize: 22,
                                height: 1.05,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const AudioWaveformVisualizer(
                            isPlaying: true,
                            barCount: 14,
                            height: 16,
                            color: AppColors.luminousBlue,
                          ),
                          const SizedBox(height: 8),
                          AppPressable(
                            semanticLabel: 'Ouvir agora Conversa Boa',
                            minSize: 36,
                            onTap: onPlayNow,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryBlue,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Ouvir agora',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.play_arrow_rounded,
                                      size: 16,
                                      color: AppColors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EpisodeListTile extends StatelessWidget {
  const _EpisodeListTile({
    required this.episode,
    required this.isPlaying,
    required this.isDownloaded,
    required this.isDownloading,
    required this.onTap,
    required this.onDownloadTap,
    required this.onPlayTap,
  });

  final PodcastEpisode episode;
  final bool isPlaying;
  final bool isDownloaded;
  final bool isDownloading;
  final VoidCallback onTap;
  final VoidCallback onDownloadTap;
  final VoidCallback onPlayTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderGray),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              height: 58,
              child: EditorialIllustration(
                slot: episode.illustration,
                imageUrl: episode.imageUrl,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    episode.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.heading3.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${episode.publishedDate} • ${episode.formattedDuration}',
                    style: AppTypography.caption.tabular,
                  ),
                ],
              ),
            ),
            AppPressable(
              semanticLabel: isDownloaded
                  ? 'Remover download'
                  : 'Baixar episódio para ouvir offline',
              minSize: 44,
              onTap: onDownloadTap,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Center(
                  child: isDownloading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primaryBlue,
                          ),
                        )
                      : Icon(
                          isDownloaded
                              ? LucideIcons.circleCheck
                              : LucideIcons.download,
                          size: 20,
                          color: isDownloaded
                              ? AppColors.success
                              : AppColors.primaryBlue,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            AppCircularPlayButton(
              isPlaying: isPlaying,
              size: 40,
              onPressed: onPlayTap,
              semanticLabel: isPlaying
                  ? 'Pausar ${episode.title}'
                  : 'Reproduzir ${episode.title}',
            ),
          ],
        ),
      ),
    );
  }
}
