import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/design_system/components/brand_logo.dart';
import '../../../core/design_system/components/buttons.dart';
import '../../../core/design_system/components/illustrations.dart';
import '../../../core/design_system/components/player_widgets.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/domain/models.dart';
import '../../../core/providers/audio_player_provider.dart';

/// TELA 04 — PLAYER DA RÁDIO
/// Faithful to reference: Deep navy/blue radial background, top back & share,
/// glowing circular rings around studio mic, Rádio Batista Silva — SEM CENSURA,
/// AO VIVO badge, waveform, 15s skip + large circular Play/Pause + 15s skip,
/// action pills (Grade de Programação, Favoritar, Compartilhar).
class RadioPlayerScreen extends ConsumerWidget {
  const RadioPlayerScreen({super.key});

  void _showShareSheet(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Link copiado: Ouça a Rádio Batista Silva — SEM CENSURA ao vivo 24h!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(audioPlayerProvider);
    final controller = ref.read(audioPlayerProvider.notifier);
    final isLiveActive = audio.sourceType == AudioSourceType.liveRadio;
    final isPlaying = isLiveActive && audio.isPlaying;
    final isLoading = isLiveActive && audio.isLoading;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.35),
            radius: 1.1,
            colors: [
              AppColors.playerRadialCenter,
              AppColors.playerDarkBg,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.xs,
              AppSpacing.screenPadding,
              AppSpacing.xl,
            ),
            child: Column(
              children: [
                // Top Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppIconButton(
                      icon: LucideIcons.chevronLeft,
                      semanticLabel: 'Voltar para Início',
                      color: AppColors.white,
                      onPressed: () => context.go('/home'),
                    ),
                    AppIconButton(
                      icon: LucideIcons.share2,
                      semanticLabel: 'Compartilhar rádio',
                      color: AppColors.white,
                      onPressed: () => _showShareSheet(context),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),

                // Glowing Concentric Rings + Studio Mic Illustration
                SizedBox(
                  width: 210,
                  height: 210,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 204,
                        height: 204,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.luminousBlue.withValues(alpha: 0.22),
                            width: 1.5,
                          ),
                        ),
                      ),
                      Container(
                        width: 168,
                        height: 168,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.luminousBlue.withValues(alpha: 0.42),
                            width: 2,
                          ),
                        ),
                      ),
                      Container(
                        width: 136,
                        height: 136,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.luminousBlue.withValues(alpha: 0.45),
                              blurRadius: 28,
                            ),
                          ],
                        ),
                        child: EditorialIllustration(
                          slot: IllustrationSlotType.studioMicrophone,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Brand Mark on Dark
                const RadioBrandLogo(isCompact: true, onDark: true),
                const SizedBox(height: AppSpacing.md),

                const LiveBadge(),
                const SizedBox(height: AppSpacing.sm),

                Text(
                  'Rádio Batista Silva',
                  style: AppTypography.heading2.copyWith(
                    color: AppColors.white,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isLiveActive ? audio.statusLabel : 'Programação ao vivo',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.white.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Waveform
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: AudioWaveformVisualizer(
                    isPlaying: isPlaying,
                    barCount: 40,
                    height: 36,
                    color: AppColors.luminousBlue,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Playback Controls: -15s, Play/Pause, +15s
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _SkipCircleButton(
                      label: '15',
                      isForward: false,
                      onTap: () =>
                          controller.seekBy(const Duration(seconds: -15)),
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    AppCircularPlayButton(
                      isPlaying: isPlaying,
                      isLoading: isLoading,
                      size: 74,
                      onPressed: () {
                        if (isLiveActive) {
                          controller.togglePlayPause();
                        } else {
                          controller.playLiveRadio();
                        }
                      },
                      semanticLabel:
                          isPlaying ? 'Pausar transmissão' : 'Ouvir transmissão',
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    _SkipCircleButton(
                      label: '15',
                      isForward: true,
                      onTap: () =>
                          controller.seekBy(const Duration(seconds: 15)),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // Bottom 3 Action Pills
                Row(
                  children: [
                    Expanded(
                      child: _PlayerActionPill(
                        icon: LucideIcons.calendarDays,
                        label: 'Grade de\nProgramação',
                        onTap: () => context.push('/schedule'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: _PlayerActionPill(
                        icon: audio.isRadioFavorited
                            ? Icons.star_rounded
                            : LucideIcons.star,
                        label: audio.isRadioFavorited ? 'Favoritada' : 'Favoritar',
                        highlighted: audio.isRadioFavorited,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          controller.toggleFavoriteRadio();
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: _PlayerActionPill(
                        icon: LucideIcons.share2,
                        label: 'Compartilhar',
                        onTap: () => _showShareSheet(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkipCircleButton extends StatelessWidget {
  const _SkipCircleButton({
    required this.label,
    required this.isForward,
    required this.onTap,
  });

  final String label;
  final bool isForward;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      semanticLabel: isForward ? 'Avançar 15 segundos' : 'Voltar 15 segundos',
      minSize: 52,
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.white.withValues(alpha: 0.45),
            width: 1.5,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              isForward ? LucideIcons.rotateCw : LucideIcons.rotateCcw,
              color: AppColors.white,
              size: 26,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: AppColors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                ).tabular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerActionPill extends StatelessWidget {
  const _PlayerActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      semanticLabel: label.replaceAll('\n', ' '),
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: highlighted
              ? AppColors.primaryBlue.withValues(alpha: 0.25)
              : AppColors.playerSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: highlighted ? AppColors.luminousBlue : AppColors.playerBorder,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: highlighted ? AppColors.luminousBlue : AppColors.white,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: AppColors.white,
                  fontSize: 11,
                  height: 1.15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
