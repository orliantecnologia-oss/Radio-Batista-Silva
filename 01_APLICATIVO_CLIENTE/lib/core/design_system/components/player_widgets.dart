import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../domain/models.dart';
import '../../providers/audio_player_provider.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'brand_logo.dart';
import 'buttons.dart';

/// Pulsing red "AO VIVO" indicator badge.
class LiveBadge extends StatefulWidget {
  const LiveBadge({super.key, this.isLive = true});

  final bool isLive;

  @override
  State<LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = AppMotion.isReducedMotion(context);
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.liveRed,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (_, _) {
              final opacity = reducedMotion ? 1.0 : 0.45 + 0.55 * _controller.value;
              return Opacity(
                opacity: opacity,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 6),
          Text(
            widget.isLive ? 'AO VIVO' : '24 HORAS',
            style: AppTypography.caption.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w800,
              fontSize: 11,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
      ),
    );
  }
}

/// Animated audio waveform bars used on Splash, Home Live Card, and Radio Player.
class AudioWaveformVisualizer extends StatefulWidget {
  const AudioWaveformVisualizer({
    super.key,
    required this.isPlaying,
    this.barCount = 34,
    this.height = 38,
    this.color = AppColors.primaryBlue,
  });

  final bool isPlaying;
  final int barCount;
  final double height;
  final Color color;

  @override
  State<AudioWaveformVisualizer> createState() =>
      _AudioWaveformVisualizerState();
}

class _AudioWaveformVisualizerState extends State<AudioWaveformVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AudioWaveformVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = AppMotion.isReducedMotion(context);
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, _) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: List.generate(widget.barCount, (index) {
                final centerFactor = 1.0 -
                    ((index - widget.barCount / 2).abs() /
                            (widget.barCount / 1.7))
                        .clamp(0.0, 0.8);
                final phase = (index * 0.45) +
                    ((widget.isPlaying && !reducedMotion)
                        ? _controller.value * math.pi * 2
                        : 0.0);
                final wave = 0.45 + 0.55 * ((math.sin(phase) + 1) / 2);
                final barHeight = math.max(
                  4.0,
                  widget.height *
                      centerFactor *
                      (widget.isPlaying ? wave : 0.55),
                );
                return Expanded(
                  child: Center(
                    child: Container(
                      width: 2.8,
                      height: barHeight,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: widget.color
                            .withValues(alpha: 0.4 + 0.6 * centerFactor),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}

/// Persistent white mini player docked above the bottom navigation bar.
class PersistentMiniPlayer extends ConsumerWidget {
  const PersistentMiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(audioPlayerProvider);
    if (!audioState.isMiniPlayerVisible) return const SizedBox.shrink();

    final controller = ref.read(audioPlayerProvider.notifier);

    return Container(
      height: AppDimensions.miniPlayerHeight,
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        0,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderGray),
        boxShadow: const [
          BoxShadow(
            color: AppColors.miniPlayerShadow,
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Compact Brand Emblem
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: () {
                if (audioState.sourceType == AudioSourceType.podcastEpisode &&
                    audioState.activeEpisode != null) {
                  context.push('/podcast/${audioState.activeEpisode!.id}');
                } else {
                  context.go('/radio');
                }
              },
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.softBlueTint,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: EdgeInsets.all(4),
                          child: RadioBrandLogo(
                            isCompact: true,
                            showSlogan: false,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (audioState.isPlaying)
                              Container(
                                width: 7,
                                height: 7,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  color: audioState.sourceType ==
                                          AudioSourceType.liveRadio
                                      ? AppColors.liveRed
                                      : AppColors.primaryBlue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            Expanded(
                              child: Text(
                                audioState.currentTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.heading3.copyWith(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          audioState.isLoading
                              ? audioState.statusLabel
                              : audioState.currentSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Play/Pause
          AppPressable(
            semanticLabel: audioState.isPlaying ? 'Pausar áudio' : 'Reproduzir áudio',
            minSize: 44,
            onTap: controller.togglePlayPause,
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppColors.navy,
                shape: BoxShape.circle,
              ),
              child: audioState.isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : Icon(
                      audioState.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: AppColors.white,
                      size: 22,
                    ),
            ),
          ),
          // Expand chevron
          AppIconButton(
            icon: LucideIcons.chevronUp,
            semanticLabel: 'Expandir player',
            color: AppColors.navy,
            onPressed: () {
              if (audioState.sourceType == AudioSourceType.podcastEpisode &&
                  audioState.activeEpisode != null) {
                context.push('/podcast/${audioState.activeEpisode!.id}');
              } else {
                context.go('/radio');
              }
            },
          ),
        ],
      ),
    );
  }
}
