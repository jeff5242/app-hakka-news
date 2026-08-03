import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/providers/auth_state.dart';
import '../../features/more/presentation/about_screen.dart';
import '../../features/more/presentation/bookmark_list_screen.dart';
import '../../features/more/presentation/general_settings_screen.dart';
import '../../features/more/presentation/more_screen.dart';
import '../../features/more/presentation/profile_screen.dart';
import '../../features/more/presentation/push_settings_screen.dart';
import '../../features/more/presentation/tts_history_screen.dart';
import '../../features/news/presentation/news_detail_screen.dart';
import '../../features/news/presentation/news_list_screen.dart';
import '../../features/news/presentation/news_search_delegate.dart';
import '../../features/news/presentation/video_screen.dart';
import '../../features/radio/presentation/radio_category_screen.dart';
import '../../features/radio/presentation/radio_player_screen.dart';
import '../../features/radio/presentation/radio_screen.dart';
import '../../features/village/presentation/village_screen.dart';
import '../../features/vote/presentation/vote_detail_screen.dart';
import '../../features/vote/presentation/vote_list_screen.dart';
import 'main_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Creates the GoRouter instance with auth-aware redirects.
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: _AuthRefreshNotifier(ref),
    redirect: (context, state) {
      final status = authState.status;
      final currentPath = state.matchedLocation;

      // Still loading — stay on splash
      if (status == AuthStatus.unknown) {
        return currentPath == '/' ? null : '/';
      }

      // Auth resolved — redirect away from splash
      if (currentPath == '/') {
        return switch (status) {
          AuthStatus.unauthenticated => '/login',
          AuthStatus.authenticated || AuthStatus.guest => '/home/news',
          AuthStatus.unknown => null,
        };
      }

      // On login page but already authenticated/guest — go to home
      if (currentPath == '/login' &&
          (status == AuthStatus.authenticated ||
              status == AuthStatus.guest)) {
        return '/home/news';
      }

      return null; // No redirect
    },
    routes: [
      // Splash
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),

      // Login
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      // Main Shell with 5 Tabs
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShell(
          navigationShell: navigationShell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/news',
                builder: (context, state) => const NewsListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/video',
                builder: (context, state) => const VideoScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/radio',
                builder: (context, state) => const RadioScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/village',
                builder: (context, state) => const VillageScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/vote',
                builder: (context, state) => const VoteListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/more',
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),

      // Detail pages (outside shell, full screen)
      GoRoute(
        path: '/news/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return NewsDetailScreen(newsId: id);
        },
      ),
      GoRoute(
        path: '/news/search',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NewsSearchScreen(),
      ),
      GoRoute(
        path: '/vote/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return VoteDetailScreen(voteId: id);
        },
      ),
      GoRoute(
        path: '/radio/player/:programId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['programId']!);
          return RadioPlayerScreen(programId: id);
        },
      ),
      GoRoute(
        path: '/radio/category/:catId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['catId']!);
          return RadioCategoryScreen(categoryId: id);
        },
      ),
      GoRoute(
        path: '/more/bookmarks',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BookmarkListScreen(),
      ),
      GoRoute(
        path: '/more/tts-history',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const TtsHistoryScreen(),
      ),
      GoRoute(
        path: '/more/push-settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PushSettingsScreen(),
      ),
      GoRoute(
        path: '/more/general-settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const GeneralSettingsScreen(),
      ),
      GoRoute(
        path: '/more/about',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: '/more/profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );
});

/// Notifies GoRouter to re-evaluate redirects when auth state changes.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(this._ref) {
    _ref.listen<AuthState>(authProvider, (prev, next) {
      if (prev?.status != next.status) {
        notifyListeners();
      }
    });
  }

  final Ref _ref;
}
