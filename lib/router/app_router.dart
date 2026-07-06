// ============================================================
//  Routeur de l'application (GoRouter)
//  - 3 onglets en bas : Accueil, Analyse (+), Profil
//  - pages secondaires empilees par-dessus
// ============================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/analyse.dart';
import '../widgets/main_scaffold.dart';
import '../screens/home_screen.dart';
import '../screens/analyse_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/plat_detail_screen.dart';
import '../screens/bilan_screen.dart';
import '../screens/goals_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/admin_screen.dart';
import '../screens/history_screen.dart';
import '../screens/verify_email_screen.dart';

// Cles de navigation pour la coquille (shell) et les onglets.
// rootNavigatorKey est publique : elle sert aussi a afficher le toast global.
final rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    // --- Coquille avec barre de navigation en bas ---
    ShellRoute(
      navigatorKey: _shellKey,
      builder: (context, state, child) => MainScaffold(child: child),
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: HomeScreen()),
        ),
        GoRoute(
          path: '/analyse',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: AnalyseScreen()),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ProfileScreen()),
        ),
      ],
    ),

    // --- Pages plein ecran (par-dessus la coquille) ---
    GoRoute(
      path: '/auth',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: '/plat/:id',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) =>
          PlatDetailScreen(platId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/bilan',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) =>
          BilanScreen(result: state.extra as AnalyseResult),
    ),
    GoRoute(
      path: '/goals',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const GoalsScreen(),
    ),
    GoRoute(
      path: '/settings',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/notifications',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/admin',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const AdminScreen(),
    ),
    GoRoute(
      path: '/history',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const HistoryScreen(),
    ),
    GoRoute(
      path: '/verify-email',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return VerifyEmailScreen(
          email: extra['email'] ?? '',
          devCode: extra['devCode'],
        );
      },
    ),
  ],
);
