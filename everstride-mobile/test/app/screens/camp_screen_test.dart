import 'package:everstride/app/router.dart';
import 'package:everstride/app/screens/camp_screen.dart';
import 'package:everstride/app/theme/app_theme.dart';
import 'package:everstride/core/errors/result.dart';
import 'package:everstride/features/auth/presentation/controllers/player_cloud_sync_controller.dart';
import 'package:everstride/features/health/data/repositories/health_repository_impl.dart';
import 'package:everstride/features/health/presentation/controllers/health_sync_controller.dart';
import 'package:everstride/features/journal/presentation/screens/journal_screen.dart';
import 'package:everstride/features/player/presentation/controllers/player_controller.dart';
import 'package:everstride/features/quest/presentation/controllers/quest_controller.dart';
import 'package:everstride/features/settings/data/repositories/app_settings_repository_impl.dart';
import 'package:everstride/features/settings/domain/entities/display_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/camp_fakes.dart';

final _probeProvider = NotifierProvider<_Probe, int>(_Probe.new);

class _Probe extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

/// Counts the changes it hears about, as the real one does for uploads.
class _ListeningCloudSync extends PlayerCloudSyncController {
  int heard = 0;

  @override
  CloudBackupStatus build() {
    ref.listen(_probeProvider, (_, _) => heard++);
    return const CloudBackupStatus.unavailable();
  }
}

void main() {
  late FakeHealthRepository health;
  late FakeHealthSyncController sync;
  late FakePlayerController player;
  late _ListeningCloudSync cloud;
  late FakeSettingsRepository settings;

  setUp(() {
    health = FakeHealthRepository();
    sync = FakeHealthSyncController();
    player = FakePlayerController();
    cloud = _ListeningCloudSync();
    settings = FakeSettingsRepository();
  });

  Future<ProviderContainer> pumpCamp(
    WidgetTester tester, {
    double textScale = 1,
  }) async {
    final container = ProviderContainer(
      overrides: [
        healthRepositoryProvider.overrideWithValue(health),
        appSettingsRepositoryProvider.overrideWithValue(settings),
        healthSyncControllerProvider.overrideWith(() => sync),
        playerControllerProvider.overrideWith(() => player),
        questControllerProvider.overrideWith(FakeQuestController.new),
        playerCloudSyncControllerProvider.overrideWith(() => cloud),
      ],
    );
    addTearDown(container.dispose);
    final router = createRouter(initialLocation: '/home');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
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
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> leaveAndResume(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('shows today\'s steps and player stats', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpCamp(tester);

    expect(find.text('3,420'), findsOneWidget);
    expect(find.text('/ 10,000 steps'), findsOneWidget);
    expect(find.text('Lv. 2'), findsOneWidget);
    expect(find.bySemanticsLabel('Energy: 143'), findsOneWidget);
    expect(find.bySemanticsLabel('Gold: 71'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('shows the saved step goal', (tester) async {
    settings.display = const DisplaySettings(dailyStepGoal: 6840);
    final semantics = tester.ensureSemantics();
    await pumpCamp(tester);
    expect(find.text('/ 6,840 steps'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('/ 6,840 steps')).value,
      contains('50%'),
    );
    semantics.dispose();
  });

  testWidgets('syncs once on open and once on resume', (tester) async {
    await pumpCamp(tester);
    expect(sync.syncCount, 1);

    await leaveAndResume(tester);
    expect(sync.syncCount, 2);
  });

  testWidgets('does not sync until the player has loaded', (tester) async {
    player = FakePlayerController(initial: null);
    await pumpCamp(tester);
    await tester.tap(find.byTooltip('Sync now'));
    expect(sync.syncCount, 0);

    player.finishLoading();
    await tester.pumpAndSettle();
    expect(sync.syncCount, 1);
  });

  testWidgets('never syncs without permission', (tester) async {
    health.granted = false;
    await pumpCamp(tester);
    await leaveAndResume(tester);

    expect(sync.syncCount, 0);
    expect(find.text('Allow step access'), findsOneWidget);
    expect(find.byTooltip('Sync now'), findsNothing);
  });

  testWidgets('permission granted in system settings syncs on resume', (
    tester,
  ) async {
    health.granted = false;
    await pumpCamp(tester);

    health.granted = true;
    await leaveAndResume(tester);

    expect(sync.syncCount, 1);
    expect(find.text('3,420'), findsOneWidget);
  });

  testWidgets('offers Health Connect when it is not available', (tester) async {
    health.available = false;
    health.granted = false;
    await pumpCamp(tester);
    expect(find.text('Install or update'), findsOneWidget);
  });

  testWidgets('tapping the counter syncs and rereads steps', (tester) async {
    await pumpCamp(tester);
    health.steps = 4000;
    await tester.tap(find.byTooltip('Sync now'));
    await tester.pumpAndSettle();

    expect(sync.syncCount, 2);
    expect(find.text('4,000'), findsOneWidget);
    expect(find.text('Steps are up to date'), findsOneWidget);
  });

  testWidgets('a failed sync says so on the counter', (tester) async {
    sync.result = const Err(Failure('nope'));
    await pumpCamp(tester);
    expect(find.text("Steps didn't sync. Tap to try again."), findsOneWidget);
  });

  testWidgets('each destination opens over Camp and back returns', (
    tester,
  ) async {
    await pumpCamp(tester);
    for (final open in [
      find.text('Adventure').last,
      find.text('Journal'),
      find.text('Character'),
      find.byTooltip('Settings'),
    ]) {
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.byType(CampScreen), findsNothing);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(CampScreen), findsOneWidget);
    }
  });

  testWidgets('Cloud Backup keeps listening while Journal covers Camp', (
    tester,
  ) async {
    final container = await pumpCamp(tester);
    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.byType(JournalScreen), findsOneWidget);

    container.read(_probeProvider.notifier).bump();
    await tester.pump();
    expect(cloud.heard, 1);
  });

  for (final (size, scale) in [
    (const Size(360, 640), 1.0),
    (const Size(360, 640), 2.0),
    (const Size(412, 915), 2.0),
    (const Size(427, 952), 1.0),
  ]) {
    testWidgets('fits $size at ${scale}x text', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpCamp(tester, textScale: scale);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });
  }
}
