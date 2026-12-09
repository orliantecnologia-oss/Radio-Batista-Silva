import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/data/prototype_seed_data.dart';
import '../../../core/design_system/components/brand_logo.dart';
import '../../../core/design_system/components/buttons.dart';
import '../../../core/design_system/components/illustrations.dart';
import '../../../core/design_system/components/navigation_widgets.dart';
import '../../../core/design_system/components/player_widgets.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/domain/models.dart';
import '../../../core/providers/app_session_provider.dart';
import '../../../core/providers/audio_player_provider.dart';

/// TELA 03 — HOME
/// Faithful to reference: Header with menu/logo/notifications, Greeting,
/// Hero Live Radio Card, Podcasts recentes (2 cards), Notícias em destaque.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openNotificationsSheet(BuildContext context, WidgetRef ref) {
    ref.read(appSessionProvider.notifier).markAllNotificationsRead();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Notificações', style: AppTypography.heading2),
                  IconButton(
                    icon: const Icon(LucideIcons.x),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ...PrototypeSeedData.notifications.map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.softBlueTint,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(
                      LucideIcons.bellRing,
                      color: AppColors.primaryBlue,
                      size: 18,
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: AppTypography.heading3.copyWith(fontSize: 14),
                  ),
                  subtitle: Text(
                    '${item.message} • ${item.timeAgo}',
                    style: AppTypography.caption,
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    context.go(item.routeTarget);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(audioPlayerProvider);
    final session = ref.watch(appSessionProvider);
    final isRadioPlaying =
        audio.sourceType == AudioSourceType.liveRadio && audio.isPlaying;
    final isRadioLoading =
        audio.sourceType == AudioSourceType.liveRadio && audio.isLoading;

    final recentPodcasts = PrototypeSeedData.episodes.take(2).toList();
    final featuredNews = PrototypeSeedData.articles.first;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.sm,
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
                  AppIconButton(
                    icon: LucideIcons.menu,
                    semanticLabel: 'Abrir menu',
                    onPressed: () =>
                        AppShellScaffold.scaffoldKey.currentState?.openDrawer(),
                  ),
                  const Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: RadioBrandLogo(isCompact: true),
                      ),
                    ),
                  ),
                  AppIconButton(
                    icon: LucideIcons.bell,
                    semanticLabel: 'Notificações',
                    badgeCount: session.unreadNotifications,
                    onPressed: () => _openNotificationsSheet(context, ref),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // 2. Greeting
              Text('Bom dia!', style: AppTypography.heading1),
              const SizedBox(height: 2),
              Text(
                'Obrigado por estar conosco!',
                style: AppTypography.bodySmall.copyWith(fontSize: 14),
              ),
              const SizedBox(height: AppSpacing.md),

              // 3. Hero Live Radio + Sponsors Carousel (4 slides)
              _HomeHeroCarousel(
                isPlaying: isRadioPlaying,
                isLoading: isRadioLoading,
                onPlayTap: () {
                  if (audio.sourceType == AudioSourceType.liveRadio) {
                    ref.read(audioPlayerProvider.notifier).togglePlayPause();
                  } else {
                    ref.read(audioPlayerProvider.notifier).playLiveRadio();
                  }
                },
                onRadioCardTap: () => context.go('/radio'),
              ),
              const SizedBox(height: AppSpacing.sectionGap),

              // 4. Podcasts recentes
              AppSectionHeader(
                title: 'Podcasts recentes',
                onActionTap: () => context.go('/podcasts'),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  for (var i = 0; i < recentPodcasts.length; i++) ...[
                    Expanded(
                      child: _HomePodcastCard(
                        episode: recentPodcasts[i],
                        onTap: () =>
                            context.push('/podcast/${recentPodcasts[i].id}'),
                        onPlayTap: () => ref
                            .read(audioPlayerProvider.notifier)
                            .playPodcastEpisode(recentPodcasts[i]),
                      ),
                    ),
                    if (i == 0) const SizedBox(width: AppSpacing.cardGap),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.sectionGap),

              // 5. Notícias em destaque
              AppSectionHeader(
                title: 'Notícias em destaque',
                onActionTap: () => context.go('/news'),
              ),
              const SizedBox(height: AppSpacing.sm),
              _HomeFeaturedNewsCard(
                article: featuredNews,
                onTap: () => context.push('/news/${featuredNews.id}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



class _HomeHeroCarousel extends StatefulWidget {
  const _HomeHeroCarousel({
    required this.isPlaying,
    required this.isLoading,
    required this.onPlayTap,
    required this.onRadioCardTap,
  });

  final bool isPlaying;
  final bool isLoading;
  final VoidCallback onPlayTap;
  final VoidCallback onRadioCardTap;

  @override
  State<_HomeHeroCarousel> createState() => _HomeHeroCarouselState();
}

class _HomeHeroCarouselState extends State<_HomeHeroCarousel> {
  final PageController _pageController = PageController();
  Timer? _autoPlayTimer;
  int _currentPage = 0;

  static const _sponsors = [
    (
      title: 'Anuncie Aqui',
      subtitle: 'Sua marca em destaque 24h na Rádio Batista Silva.',
      cta: 'Fale Conosco',
      colorStart: Color(0xFF0A2E5C),
      colorEnd: Color(0xFF078CEB),
      imageAsset: 'assets/images/sponsor_01.jpg',
    ),
    (
      title: 'Seu Negócio na Rádio',
      subtitle: 'Alcance milhares de ouvintes em toda a Paraíba.',
      cta: 'Patrocinador Oficial',
      colorStart: Color(0xFF071A3A),
      colorEnd: Color(0xFF003D83),
      imageAsset: 'assets/images/sponsor_02.jpg',
    ),
    (
      title: 'Parcerias & Eventos',
      subtitle: 'Divulgue sua marca, show ou campanha sem censura.',
      cta: 'Saiba Mais',
      colorStart: Color(0xFF0F3D6E),
      colorEnd: Color(0xFF0075D9),
      imageAsset: 'assets/images/sponsor_03.jpg',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_currentPage + 1) % 4;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 208,
          child: PageView.builder(
            controller: _pageController,
            itemCount: 4,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              if (index == 0) {
                return SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: _LiveRadioHeroCard(
                    isPlaying: widget.isPlaying,
                    isLoading: widget.isLoading,
                    onPlayTap: widget.onPlayTap,
                    onCardTap: widget.onRadioCardTap,
                  ),
                );
              }
              final sponsor = _sponsors[index - 1];
              return _SponsorBannerCard(
                title: sponsor.title,
                subtitle: sponsor.subtitle,
                ctaLabel: sponsor.cta,
                colorStart: sponsor.colorStart,
                colorEnd: sponsor.colorEnd,
                imageAsset: sponsor.imageAsset,
                onTap: () => context.push('/about'),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            final active = index == _currentPage;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: active ? AppColors.primaryBlue : AppColors.borderGray,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _SponsorBannerCard extends StatelessWidget {
  const _SponsorBannerCard({
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.colorStart,
    required this.colorEnd,
    required this.onTap,
    this.imageAsset,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final Color colorStart;
  final Color colorEnd;
  final VoidCallback onTap;
  final String? imageAsset;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colorStart, colorEnd],
          ),
        ),
        child: imageAsset != null
            ? Image.asset(
                imageAsset!,
                fit: BoxFit.cover,
                gaplessPlayback: true,
              )
            : Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _SponsorIllustrationPainter(accent: colorEnd),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      'PATROCINADO',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  Icon(
                    LucideIcons.megaphone,
                    color: AppColors.white.withValues(alpha: 0.85),
                    size: 20,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.heading2.copyWith(
                      color: AppColors.white,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.white.withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  ctaLabel,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
          ],
        ),
      ),
    );
  }
}



class _LiveRadioHeroCard extends StatelessWidget {
  const _LiveRadioHeroCard({
    required this.isPlaying,
    required this.isLoading,
    required this.onPlayTap,
    required this.onCardTap,
  });

  final bool isPlaying;
  final bool isLoading;
  final VoidCallback onPlayTap;
  final VoidCallback onCardTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCardTap,
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.deepBlue, AppColors.navy],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepBlue.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Full-bleed custom studio banner background
            Positioned.fill(
              child: Image.asset(
                'assets/images/banner_home_radio.jpg',
                fit: BoxFit.cover,
              ),
            ),
            // Left readability gradient
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xEB071A3A),
                      Color(0xB8003D83),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const LiveBadge(),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Rádio\nBatista Silva',
                              style: AppTypography.heading1.copyWith(
                                color: AppColors.white,
                                fontSize: 24,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Transmissão 24 horas',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppCircularPlayButton(
                        isPlaying: isPlaying,
                        isLoading: isLoading,
                        size: 64,
                        onPressed: onPlayTap,
                        semanticLabel:
                            isPlaying ? 'Pausar rádio ao vivo' : 'Ouvir rádio ao vivo',
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AudioWaveformVisualizer(
                    isPlaying: isPlaying,
                    barCount: 38,
                    height: 24,
                    color: AppColors.luminousBlue,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomePodcastCard extends StatelessWidget {
  const _HomePodcastCard({
    required this.episode,
    required this.onTap,
    required this.onPlayTap,
  });

  final PodcastEpisode episode;
  final VoidCallback onTap;
  final VoidCallback onPlayTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 112,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            EditorialIllustration(
              slot: episode.illustration,
              imageUrl: episode.imageUrl,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.08),
                    AppColors.navy.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      episode.programName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.heading3.copyWith(
                        color: AppColors.white,
                        fontSize: 14,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  AppPressable(
                    semanticLabel: 'Reproduzir ${episode.programName}',
                    minSize: AppDimensions.minTapTarget,
                    onTap: onPlayTap,
                    child: Center(
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 20,
                          color: AppColors.navy,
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
    );
  }
}

class _HomeFeaturedNewsCard extends StatelessWidget {
  const _HomeFeaturedNewsCard({
    required this.article,
    required this.onTap,
  });

  final NewsArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.borderGray),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 104,
              height: 82,
              child: EditorialIllustration(
                slot: article.illustration,
                imageUrl: article.imageUrl,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.heading3.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    article.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          article.sourceName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SponsorIllustrationPainter extends CustomPainter {
  _SponsorIllustrationPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rightCenter = Offset(size.width * 0.85, size.height * 0.45);
    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(
        rightCenter,
        size.height * (0.22 * i),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.08 - (i * 0.015))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    canvas.drawCircle(
      rightCenter,
      size.height * 0.32,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: 0.35),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: rightCenter, radius: size.height * 0.35),
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _SponsorIllustrationPainter oldDelegate) =>
      oldDelegate.accent != accent;
}
