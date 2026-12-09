import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/components/brand_logo.dart';
import '../../../core/design_system/components/buttons.dart';
import '../../../core/design_system/components/illustrations.dart';
import '../../../core/design_system/components/player_widgets.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/providers/audio_player_provider.dart';

/// TELA 01 — SPLASH SCREEN
/// Faithful to reference: white canvas, light-blue side curves, vertical mic logo,
/// "SEM CENSURA", "Informação, música e conexão", blue waveform, two CTAs, bottom waves.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final safePadding = MediaQuery.viewPaddingOf(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          const WaveBackgroundDecoration(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xl,
                    safePadding.bottom + AppSpacing.huge,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - AppSpacing.huge,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(height: AppSpacing.md),
                        // Brand Mark + Slogan
                        Column(
                          children: [
                            const RadioBrandLogo(isCompact: false),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              'Informação, música e conexão',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodyLarge.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: AudioWaveformVisualizer(
                                isPlaying: true,
                                barCount: 36,
                                height: 42,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        // Bottom CTAs
                        Column(
                          children: [
                            AppPrimaryButton(
                              label: 'COMEÇAR A OUVIR',
                              icon: Icons.play_arrow_rounded,
                              onPressed: () {
                                ref
                                    .read(audioPlayerProvider.notifier)
                                    .playLiveRadio();
                                context.go('/home');
                              },
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AppSecondaryButton(
                              label: 'Explorar conteúdo',
                              onPressed: () => context.go('/login'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
