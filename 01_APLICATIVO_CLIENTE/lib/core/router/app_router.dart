import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/about/presentation/about_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/downloads/presentation/downloads_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/news/presentation/news_detail_screen.dart';
import '../../features/news/presentation/news_screen.dart';
import '../../features/podcasts/presentation/podcast_episode_screen.dart';
import '../../features/podcasts/presentation/podcasts_screen.dart';
import '../../features/radio/presentation/radio_player_screen.dart';
import '../../features/schedule/presentation/schedule_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../design_system/components/navigation_widgets.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/schedule',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ScheduleScreen(),
    ),
    GoRoute(
      path: '/downloads',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const DownloadsScreen(),
    ),
    GoRoute(
      path: '/about',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AboutScreen(),
    ),
    GoRoute(
      path: '/podcast/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => PodcastEpisodeScreen(
        episodeId: state.pathParameters['id'] ?? '',
      ),
    ),
    GoRoute(
      path: '/news/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => NewsDetailScreen(
        articleId: state.pathParameters['id'] ?? '',
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShellScaffold(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/radio',
              builder: (context, state) => const RadioPlayerScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/podcasts',
              builder: (context, state) => const PodcastsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/news',
              builder: (context, state) => const NewsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
