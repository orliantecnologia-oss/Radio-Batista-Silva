import 'package:flutter/material.dart';

/// Motion tokens aligned with Emil Kowalski & Flutter Motion Engineering.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration medium = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 320);

  static const Curve easeOutStrong = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;

  static const double pressScale = 0.96;

  static bool isReducedMotion(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context);
  }
}
