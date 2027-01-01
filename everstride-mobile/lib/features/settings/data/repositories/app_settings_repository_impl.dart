import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/display_settings.dart';
import '../../domain/repositories/app_settings_repository.dart';

class AppSettingsRepositoryImpl implements AppSettingsRepository {
  AppSettingsRepositoryImpl(this._db);

  final AppDatabase _db;

  static const _settingsId = 0;

  @override
  Future<Result<bool>> getOnboardingCompleted() async {
    try {
      final row = await (_db.select(
        _db.appSettings,
      )..where((t) => t.id.equals(_settingsId))).getSingleOrNull();
      return Ok(row?.onboardingCompleted ?? false);
    } catch (e) {
      AppLogger.error('settings.state', 'Failed to read onboarding status', e);
      return Err(Failure('Failed to read onboarding status', cause: e));
    }
  }

  @override
  Future<Result<bool>> setOnboardingCompleted(bool value) async {
    try {
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(
              id: Value(_settingsId),
              onboardingCompleted: Value(value),
            ),
          );
      AppLogger.debug('settings.state', 'Set onboardingCompleted=$value');
      return const Ok(true);
    } catch (e) {
      AppLogger.error('settings.state', 'Failed to save onboarding status', e);
      return Err(Failure('Failed to save onboarding status', cause: e));
    }
  }

  @override
  Future<Result<String?>> getLinkedCloudUserId() async {
    try {
      final row = await (_db.select(
        _db.appSettings,
      )..where((t) => t.id.equals(_settingsId))).getSingleOrNull();
      return Ok(row?.linkedCloudUserId);
    } catch (e) {
      AppLogger.error('settings.state', 'Failed to read linked cloud user', e);
      return Err(Failure('Failed to read linked cloud user', cause: e));
    }
  }

  @override
  Future<Result<bool>> setLinkedCloudUserId(String? userId) async {
    try {
      final existing = await (_db.select(
        _db.appSettings,
      )..where((t) => t.id.equals(_settingsId))).getSingleOrNull();
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion(
              id: const Value(_settingsId),
              onboardingCompleted: Value(
                existing?.onboardingCompleted ?? false,
              ),
              linkedCloudUserId: Value(userId),
            ),
          );
      return const Ok(true);
    } catch (e) {
      AppLogger.error('settings.state', 'Failed to save linked cloud user', e);
      return Err(Failure('Failed to save linked cloud user', cause: e));
    }
  }

  @override
  Future<Result<DisplaySettings>> getDisplaySettings() async {
    try {
      final row = await (_db.select(
        _db.appSettings,
      )..where((t) => t.id.equals(_settingsId))).getSingleOrNull();
      if (row == null) return const Ok(DisplaySettings());
      return Ok(
        DisplaySettings(
          dailyStepGoal: row.dailyStepGoal,
          themeMode:
              AppThemeMode.values.asNameMap()[row.themeMode] ??
              AppThemeMode.system,
        ),
      );
    } catch (e) {
      AppLogger.error('settings.state', 'Failed to read display settings', e);
      return Err(Failure('Failed to read display settings', cause: e));
    }
  }

  @override
  Future<Result<bool>> setDailyStepGoal(int goal) => _saveDisplaySetting(
    AppSettingsCompanion(
      id: const Value(_settingsId),
      dailyStepGoal: Value(goal),
    ),
  );

  @override
  Future<Result<bool>> setThemeMode(AppThemeMode mode) => _saveDisplaySetting(
    AppSettingsCompanion(
      id: const Value(_settingsId),
      themeMode: Value(mode.name),
    ),
  );

  /// Writes only the columns set in [change]. The others keep their values.
  Future<Result<bool>> _saveDisplaySetting(AppSettingsCompanion change) async {
    try {
      await _db.into(_db.appSettings).insertOnConflictUpdate(change);
      return const Ok(true);
    } catch (e) {
      AppLogger.error('settings.state', 'Failed to save display setting', e);
      return Err(Failure("That change wasn't saved. Try again.", cause: e));
    }
  }
}

final appSettingsRepositoryProvider = Provider<AppSettingsRepository>((ref) {
  return AppSettingsRepositoryImpl(ref.watch(appDatabaseProvider));
});
