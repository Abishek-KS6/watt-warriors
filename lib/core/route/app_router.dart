import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/room_detail/presentation/room_detail_screen.dart';
import '../../features/alerts/presentation/alerts_screen.dart';
import '../../features/analytics/presentation/analytics_screen.dart';
import '../../features/heatmap/presentation/heatmap_screen.dart';
import '../../features/leaderboard/presentation/leaderboard_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isOnAuth = state.matchedLocation == '/login' ||
                       state.matchedLocation == '/splash';

      if (!isLoggedIn && !isOnAuth) return '/login';
      if (isLoggedIn && state.matchedLocation == '/login') return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/splash',     builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login',      builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/dashboard',  builder: (_, __) => const DashboardScreen()),
      GoRoute(
        path: '/room/:roomId',
        builder: (_, state) => RoomDetailScreen(
          roomId: state.pathParameters['roomId']!,
        ),
      ),
      GoRoute(path: '/heatmap',    builder: (_, __) => const HeatmapScreen()),
      GoRoute(path: '/alerts',     builder: (_, __) => const AlertsScreen()),
      GoRoute(path: '/analytics',  builder: (_, __) => const AnalyticsScreen()),
      GoRoute(path: '/leaderboard',builder: (_, __) => const LeaderboardScreen()),
      GoRoute(path: '/settings',   builder: (_, __) => const SettingsScreen()),
    ],
  );
}