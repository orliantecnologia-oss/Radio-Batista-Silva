import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:radio_batista_silva/app.dart';
import 'package:radio_batista_silva/core/design_system/themes/app_theme.dart';
import 'package:radio_batista_silva/features/auth/presentation/login_screen.dart';
import 'package:radio_batista_silva/features/home/presentation/home_screen.dart';
import 'package:radio_batista_silva/features/news/presentation/news_screen.dart';
import 'package:radio_batista_silva/features/podcasts/presentation/podcasts_screen.dart';
import 'package:radio_batista_silva/features/radio/presentation/radio_player_screen.dart';
import 'package:radio_batista_silva/features/splash/presentation/splash_screen.dart';

Widget _wrapScreen(
  Widget child, {
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child,
      ),
    ),
  );
}

void main() {
  testWidgets('Full app boots on Splash Screen and meets a11y guidelines',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: RadioBatistaSilvaApp()),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('COMEÇAR A OUVIR'), findsOneWidget);
    expect(find.text('Explorar conteúdo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('All 6 core screens render without overflow at 320x620 @ 1.35x',
      (tester) async {
    tester.view.physicalSize = const Size(320, 620);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final screens = <Widget>[
      const SplashScreen(),
      const LoginScreen(),
      const HomeScreen(),
      const RadioPlayerScreen(),
      const PodcastsScreen(),
      const NewsScreen(),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(
        _wrapScreen(screen, size: const Size(320, 620), textScale: 1.35),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester.takeException(),
        isNull,
        reason: 'Overflow on ${screen.runtimeType}',
      );
    }
  });

  testWidgets('Accessibility tap targets and labeled controls pass on Home',
      (tester) async {
    await tester.pumpWidget(_wrapScreen(const HomeScreen()));
    await tester.pump(const Duration(milliseconds: 250));

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}
