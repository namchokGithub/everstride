import 'package:everstride/app/theme/app_theme.dart';
import 'package:everstride/core/errors/result.dart';
import 'package:everstride/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:everstride/features/auth/domain/repositories/auth_repository.dart';
import 'package:everstride/features/auth/presentation/controllers/player_cloud_sync_controller.dart';
import 'package:everstride/features/auth/presentation/screens/auth_screen.dart';
import 'package:everstride/features/health/data/repositories/health_repository_impl.dart';
import 'package:everstride/features/health/presentation/controllers/health_sync_controller.dart';
import 'package:everstride/features/player/presentation/controllers/player_controller.dart';
import 'package:everstride/features/player/presentation/screens/character_screen.dart';
import 'package:everstride/features/settings/data/repositories/app_settings_repository_impl.dart';
import 'package:everstride/features/settings/domain/entities/display_settings.dart';
import 'package:everstride/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../support/camp_fakes.dart';

class _FakeAuth implements AuthRepository {
  _FakeAuth({this.signedIn = false, this.isAvailable = true});

  final bool signedIn;
  @override
  final bool isAvailable;
  int signOutCount = 0;

  @override
  AuthUser? get currentUser =>
      signedIn ? const AuthUser(id: 'u1', email: 'walker@example.com') : null;
  @override
  Stream<AuthUser?> authStateChanges() => const Stream.empty();
  @override
  Future<Result<AuthSignUpOutcome>> signUp({
    required String email,
    required String password,
  }) async => const Err(Failure('unused'));
  @override
  Future<Result<AuthUser>> signIn({
    required String email,
    required String password,
  }) async => const Err(Failure('Wrong email or password'));
  @override
  Future<Result<bool>> signOut() async {
    signOutCount++;
    return const Ok(true);
  }
}

class _FakeCloud extends PlayerCloudSyncController {
  _FakeCloud(this.initial);

  final CloudBackupStatus initial;
  final calls = <String>[];

  @override
  CloudBackupStatus build() => initial;
  @override
  Future<void> retry() async => calls.add('retry');
  @override
  Future<void> restoreCloudBackup() async => calls.add('restore');
  @override
  Future<void> confirmOverwrite() async => calls.add('replace');
}

void main() {
  late FakeHealthSyncController sync;
  late _FakeCloud cloud;
  late FakeSettingsRepository settings;

  setUp(() => settings = FakeSettingsRepository());

  Future<void> pumpSettings(
    WidgetTester tester, {
    _FakeAuth? auth,
    CloudBackupStatus backup = const CloudBackupStatus.idle(),
    double textScale = 1,
  }) async {
    sync = FakeHealthSyncController();
    cloud = _FakeCloud(backup);
    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
        GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
        GoRoute(path: '/character', builder: (_, _) => const CharacterScreen()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          healthRepositoryProvider.overrideWithValue(FakeHealthRepository()),
          appSettingsRepositoryProvider.overrideWithValue(settings),
          healthSyncControllerProvider.overrideWith(() => sync),
          authRepositoryProvider.overrideWithValue(auth ?? _FakeAuth()),
          playerCloudSyncControllerProvider.overrideWith(() => cloud),
          playerControllerProvider.overrideWith(FakePlayerController.new),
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
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('tapping Data & Sync starts a health sync', (tester) async {
    await pumpSettings(tester);
    await tapText(tester, 'Data & Sync');
    expect(sync.syncCount, 1);
  });

  testWidgets('a guest can sign in but not sign out', (tester) async {
    await pumpSettings(tester);
    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Sign Out'), findsNothing);

    await tapText(tester, 'Account');
    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('Account does nothing when Cloud Backup is not configured', (
    tester,
  ) async {
    await pumpSettings(tester, auth: _FakeAuth(isAvailable: false));
    expect(find.text('Cloud Backup unavailable'), findsOneWidget);
    await tapText(tester, 'Account');
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('a signed-in player sees their email and can sign out', (
    tester,
  ) async {
    final auth = _FakeAuth(signedIn: true);
    await pumpSettings(tester, auth: auth);
    expect(find.text('walker@example.com'), findsOneWidget);
    await tapText(tester, 'Sign Out');
    expect(auth.signOutCount, 1);
  });

  for (final (label, call) in [
    ('Restore cloud backup', 'restore'),
    ('Replace cloud backup', 'replace'),
    ('Cancel', null),
  ]) {
    testWidgets('an existing backup waits for a choice: $label', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        auth: _FakeAuth(signedIn: true),
        backup: const CloudBackupStatus.confirmationRequired(),
      );
      await tapText(tester, 'Review');
      expect(cloud.calls, isEmpty);
      await tapText(tester, label);
      expect(cloud.calls, [?call]);
    });
  }

  testWidgets('a failed backup shows the reason and retries', (tester) async {
    await pumpSettings(
      tester,
      auth: _FakeAuth(signedIn: true),
      backup: const CloudBackupStatus.failed('No connection'),
    );
    expect(find.text('No connection'), findsOneWidget);
    await tapText(tester, 'Retry');
    expect(cloud.calls, ['retry']);
  });

  testWidgets('View Profile opens Character with the player stats', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpSettings(tester);
    await tapText(tester, 'View Profile');
    expect(find.text('Lv. 2'), findsOneWidget);
    expect(find.text('EXP 145 / 200'), findsOneWidget);
    expect(find.bySemanticsLabel('Energy: 143'), findsOneWidget);
    expect(find.bySemanticsLabel('Gold: 71'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a failed sign-in shows its message', (tester) async {
    await pumpSettings(tester);
    await tapText(tester, 'Account');
    await tester.enterText(find.byType(TextField).first, 'a@example.com');
    await tester.enterText(find.byType(TextField).last, 'secret');
    await tester.tap(find.text('Sign In').last);
    await tester.pumpAndSettle();
    expect(find.text('Wrong email or password'), findsOneWidget);
  });

  testWidgets('Goals saves a new step goal', (tester) async {
    await pumpSettings(tester);
    await tapText(tester, 'Goals');
    await tester.tap(find.byTooltip('Lower the goal'));
    await tester.tap(find.byTooltip('Lower the goal'));
    await tester.pump();
    expect(settings.display.dailyStepGoal, 10000);

    await tapText(tester, 'Save');
    expect(settings.display.dailyStepGoal, 9000);
    expect(find.text('9,000 steps a day'), findsOneWidget);
  });

  testWidgets('Goals stays within its limits', (tester) async {
    settings.display = const DisplaySettings(dailyStepGoal: 1500);
    await pumpSettings(tester);
    await tapText(tester, 'Goals');
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('Lower the goal'));
      await tester.pump();
    }
    await tapText(tester, 'Save');
    expect(settings.display.dailyStepGoal, 1000);
  });

  testWidgets('Goals keeps the dialog open when saving fails', (tester) async {
    settings.failWrites = true;
    await pumpSettings(tester);
    await tapText(tester, 'Goals');
    await tester.tap(find.byTooltip('Raise the goal'));
    await tapText(tester, 'Save');
    expect(find.text('Not saved'), findsOneWidget);

    await tapText(tester, 'Cancel');
    expect(find.text('10,000 steps a day'), findsOneWidget);
  });

  testWidgets('Appearance saves the choice right away', (tester) async {
    await pumpSettings(tester);
    await tapText(tester, 'Appearance');
    await tapText(tester, 'Dark');
    expect(settings.display.themeMode, AppThemeMode.dark);
    await tapText(tester, 'Done');
    expect(find.text('Dark'), findsOneWidget);
  });

  testWidgets('Settings, the backup dialog, Character, and Sign In fit '
      '360 x 640 at 200% text size', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpSettings(
      tester,
      auth: _FakeAuth(signedIn: true),
      backup: const CloudBackupStatus.confirmationRequired(),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await tapText(tester, 'Review');
    expect(tester.takeException(), isNull);
    await tapText(tester, 'Cancel');
    await tapText(tester, 'Goals');
    expect(tester.takeException(), isNull);
    await tapText(tester, 'Cancel');
    await tapText(tester, 'Appearance');
    expect(tester.takeException(), isNull);
    await tapText(tester, 'Done');
    await tapText(tester, 'View Profile');
    expect(tester.takeException(), isNull);

    await pumpSettings(tester, textScale: 2);
    await tapText(tester, 'Account');
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
