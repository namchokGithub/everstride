import 'package:everstride/app/screens/onboarding_screen.dart';
import 'package:everstride/app/screens/permission_screen.dart';
import 'package:everstride/app/screens/splash_screen.dart';
import 'package:everstride/app/theme/app_theme.dart';
import 'package:everstride/core/errors/result.dart';
import 'package:everstride/features/health/data/repositories/health_repository_impl.dart';
import 'package:everstride/features/settings/data/repositories/app_settings_repository_impl.dart';
import 'package:everstride/features/settings/domain/repositories/app_settings_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/camp_fakes.dart';

class _FakeSettings implements AppSettingsRepository {
  bool completed = false;

  @override
  Future<Result<bool>> getOnboardingCompleted() async => Ok(completed);
  @override
  Future<Result<bool>> setOnboardingCompleted(bool value) async {
    completed = value;
    return const Ok(true);
  }

  @override
  Future<Result<String?>> getLinkedCloudUserId() async => const Ok(null);
  @override
  Future<Result<bool>> setLinkedCloudUserId(String? userId) async =>
      const Ok(true);
}

void main() {
  late _FakeSettings settings;
  late FakeHealthRepository health;

  setUp(() {
    settings = _FakeSettings();
    health = FakeHealthRepository(granted: false);
  });

  Future<void> pumpAt(
    WidgetTester tester,
    String location, {
    double textScale = 1,
  }) async {
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
        GoRoute(
          path: '/onboarding',
          builder: (_, _) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/permission',
          builder: (_, _) => const PermissionScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('Camp reached')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSettingsRepositoryProvider.overrideWithValue(settings),
          healthRepositoryProvider.overrideWithValue(health),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
  }

  testWidgets('splash opens onboarding for a new player', (tester) async {
    await pumpAt(tester, '/splash');
    expect(find.text('Every step shapes your journey.'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('splash opens Camp for a returning player', (tester) async {
    settings.completed = true;
    await pumpAt(tester, '/splash');
    await tester.pumpAndSettle();
    expect(find.text('Camp reached'), findsOneWidget);
  });

  for (var page = 1; page <= 3; page++) {
    testWidgets('Get Started works from onboarding page $page', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpAt(tester, '/onboarding');
      await tester.pumpAndSettle();
      for (var i = 1; i < page; i++) {
        await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
        await tester.pumpAndSettle();
      }
      expect(find.bySemanticsLabel('Page $page of 3'), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      expect(find.byType(PermissionScreen), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('Not now reaches Camp without asking for permission', (
    tester,
  ) async {
    await pumpAt(tester, '/permission');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(find.text('Camp reached'), findsOneWidget);
    expect(settings.completed, isTrue);
    expect(health.requestCount, 0);
  });

  testWidgets('Continue asks once and reaches Camp even when denied', (
    tester,
  ) async {
    await pumpAt(tester, '/permission');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Camp reached'), findsOneWidget);
    expect(settings.completed, isTrue);
    expect(health.requestCount, 1);
  });

  for (final location in ['/splash', '/onboarding', '/permission']) {
    testWidgets('$location fits 360 x 640 at 200% text size', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpAt(tester, location, textScale: 2);
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }
}
