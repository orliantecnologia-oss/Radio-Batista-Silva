import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Tactile press wrapper with >= 48dp hit target, scale feedback, haptics and semantics.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.onTap,
    required this.child,
    this.semanticLabel,
    this.isButton = true,
    this.minSize = AppDimensions.minTapTarget,
    this.haptic = true,
  });

  final VoidCallback? onTap;
  final Widget child;
  final String? semanticLabel;
  final bool isButton;
  final double minSize;
  final bool haptic;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    setState(() => _pressed = true);
  }

  void _handleTapEnd() {
    if (_pressed) setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = AppMotion.isReducedMotion(context);
    final scale = (!reducedMotion && _pressed) ? AppMotion.pressScale : 1.0;

    return Semantics(
      button: widget.isButton,
      enabled: widget.onTap != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapUp: (_) => _handleTapEnd(),
        onTapCancel: _handleTapEnd,
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) {
                  HapticFeedback.lightImpact();
                }
                widget.onTap!();
              },
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: widget.minSize,
            minHeight: widget.minSize,
          ),
          child: AnimatedScale(
            scale: scale,
            duration: AppMotion.fast,
            curve: AppMotion.easeOutStrong,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.height = AppDimensions.buttonHeight,
    this.borderRadius = AppRadius.pill,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: height,
      child: AppPressable(
        semanticLabel: label,
        onTap: isLoading ? null : onPressed,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: onPressed == null
                ? null
                : const LinearGradient(
                    colors: [AppColors.primaryBlue, AppColors.actionBlue],
                  ),
            color: onPressed == null ? AppColors.borderGray : null,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: onPressed == null
                ? null
                : [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.white,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (icon != null) ...[
                            Icon(icon, color: AppColors.white, size: 18),
                            const SizedBox(width: AppSpacing.xs),
                          ],
                          Text(
                            label,
                            style: AppTypography.button.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.fullWidth = true,
    this.height = AppDimensions.buttonHeight,
    this.borderRadius = AppRadius.pill,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool fullWidth;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: height,
      child: AppPressable(
        semanticLabel: label,
        onTap: onPressed,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: AppColors.primaryBlue.withValues(alpha: 0.45),
              width: 1.4,
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Text(
                      label,
                      style: AppTypography.button.copyWith(
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppCircularPlayButton extends StatelessWidget {
  const AppCircularPlayButton({
    super.key,
    required this.isPlaying,
    required this.onPressed,
    this.isLoading = false,
    this.size = 64,
    this.filledBlue = true,
    this.semanticLabel,
  });

  final bool isPlaying;
  final VoidCallback onPressed;
  final bool isLoading;
  final double size;
  final bool filledBlue;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      semanticLabel: semanticLabel ?? (isPlaying ? 'Pausar' : 'Reproduzir'),
      minSize: size,
      onTap: onPressed,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: filledBlue
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.luminousBlue, AppColors.actionBlue],
                )
              : null,
          color: filledBlue ? null : AppColors.white,
          border: filledBlue
              ? Border.all(color: AppColors.white.withValues(alpha: 0.7), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlue.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: size * 0.42,
                  height: size * 0.42,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: filledBlue ? AppColors.white : AppColors.primaryBlue,
                  ),
                )
              : Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  size: size * 0.54,
                  color: filledBlue ? AppColors.white : AppColors.primaryBlue,
                ),
        ),
      ),
    );
  }
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.color = AppColors.navy,
    this.backgroundColor,
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String semanticLabel;
  final Color color;
  final Color? backgroundColor;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      semanticLabel: semanticLabel,
      onTap: onPressed,
      child: Container(
        width: 48,
        height: 48,
        decoration: backgroundColor != null
            ? BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
              )
            : null,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            if (badgeCount > 0)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.liveRed,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
