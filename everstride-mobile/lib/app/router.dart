import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../features/adventure/presentation/models/adventure_result.dart';
import '../features/adventure/presentation/screens/adventure_progress_screen.dart';
import '../features/adventure/presentation/screens/adventure_result_screen.dart';
import '../features/adventure/presentation/screens/adventure_screen.dart';
import '../features/auth/presentation/screens/auth_screen.dart';
import '../features/journal/presentation/screens/journal_screen.dart';
import '../features/player/presentation/screens/character_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import 'screens/camp_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/permission_screen.dart';
import 'screens/splash_screen.dart';
import 'shell/app_shell.dart';
import 'ui/ui_kit_screen.dart';

final router = createRouter();

GoRouter createRouter({String initialLocation = '/splash'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    if (kDebugMode)
      GoRoute(
        path: '/ui-kit',
        builder: (context, state) => const UiKitScreen(),
      ),
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/permission',
      builder: (context, state) => const PermissionScreen(),
    ),
    // Camp is the base. The other screens are pushed on top of it.
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: '/home', builder: (context, state) => const CampScreen()),
        GoRoute(
          path: '/adventure',
          builder: (context, state) => const AdventureScreen(),
        ),
        GoRoute(
          path: '/adventure-progress',
          builder: (context, state) =>
              AdventureProgressScreen(result: state.extra as AdventureResult),
        ),
        GoRoute(
          path: '/adventure-result',
          builder: (context, state) =>
              AdventureResultScreen(result: state.extra as AdventureResult),
        ),
        GoRoute(
          path: '/journal',
          builder: (context, state) => const JournalScreen(),
        ),
        GoRoute(
          path: '/character',
          builder: (context, state) => const CharacterScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      ],
    ),
  ],
);
