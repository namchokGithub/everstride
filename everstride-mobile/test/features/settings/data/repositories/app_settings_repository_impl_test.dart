import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:everstride/core/database/app_database.dart';
import 'package:everstride/core/errors/result.dart';
import 'package:everstride/features/settings/data/repositories/app_settings_repository_impl.dart';
import 'package:everstride/features/settings/domain/entities/display_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late AppSettingsRepositoryImpl repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = AppSettingsRepositoryImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('getOnboardingCompleted returns false when no row exists', () async {
    final result = await repository.getOnboardingCompleted();
    expect((result as Ok<bool>).value, false);
  });

  test(
    'setOnboardingCompleted(true) then getOnboardingCompleted returns true',
    () async {
      final setResult = await repository.setOnboardingCompleted(true);
      expect(setResult, isA<Ok<bool>>());

      final getResult = await repository.getOnboardingCompleted();
      expect((getResult as Ok<bool>).value, true);
    },
  );

  test('setOnboardingCompleted overwrites the existing row', () async {
    await repository.setOnboardingCompleted(true);
    await repository.setOnboardingCompleted(false);

    final result = await repository.getOnboardingCompleted();
    expect((result as Ok<bool>).value, false);
  });

  test('display settings have defaults before anything is saved', () async {
    final result = await repository.getDisplaySettings();
    final settings = (result as Ok<DisplaySettings>).value;
    expect(settings.dailyStepGoal, 10000);
    expect(settings.themeMode, AppThemeMode.system);
  });

  test('saving one setting never resets another', () async {
    await repository.setOnboardingCompleted(true);
    await repository.setLinkedCloudUserId('user-1');
    await repository.setDailyStepGoal(6500);
    await repository.setThemeMode(AppThemeMode.dark);
    // Write the older settings again, after the new ones.
    await repository.setLinkedCloudUserId('user-2');
    await repository.setOnboardingCompleted(true);

    final display =
        (await repository.getDisplaySettings() as Ok<DisplaySettings>).value;
    expect(display.dailyStepGoal, 6500);
    expect(display.themeMode, AppThemeMode.dark);
    expect(
      (await repository.getLinkedCloudUserId() as Ok<String?>).value,
      'user-2',
    );
    expect(
      (await repository.getOnboardingCompleted() as Ok<bool>).value,
      isTrue,
    );
  });

  test('an unknown saved theme falls back to system', () async {
    await database
        .into(database.appSettings)
        .insert(
          const AppSettingsCompanion(id: Value(0), themeMode: Value('sepia')),
        );
    final result = await repository.getDisplaySettings();
    expect(
      (result as Ok<DisplaySettings>).value.themeMode,
      AppThemeMode.system,
    );
  });
}
