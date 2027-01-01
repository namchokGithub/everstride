import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/result.dart';
import '../../data/repositories/app_settings_repository_impl.dart';
import '../../domain/entities/display_settings.dart';
import '../../domain/repositories/app_settings_repository.dart';

/// Starts with the defaults, then shows the saved values once they are read.
class DisplaySettingsController extends Notifier<DisplaySettings> {
  /// Keeps a slow first read from replacing a choice the player just made.
  var _changed = false;

  @override
  DisplaySettings build() {
    unawaited(_load());
    return const DisplaySettings();
  }

  Future<void> _load() async {
    final result = await ref
        .read(appSettingsRepositoryProvider)
        .getDisplaySettings();
    if (!ref.mounted || _changed) return;
    if (result case Ok(:final value)) state = value;
  }

  Future<Result<bool>> setDailyStepGoal(int goal) => _save(
    (repository) => repository.setDailyStepGoal(goal),
    (settings) => settings.copyWith(dailyStepGoal: goal),
  );

  Future<Result<bool>> setThemeMode(AppThemeMode mode) => _save(
    (repository) => repository.setThemeMode(mode),
    (settings) => settings.copyWith(themeMode: mode),
  );

  /// Shows a change only after it is saved.
  Future<Result<bool>> _save(
    Future<Result<bool>> Function(AppSettingsRepository) write,
    DisplaySettings Function(DisplaySettings) change,
  ) async {
    final result = await write(ref.read(appSettingsRepositoryProvider));
    if (ref.mounted && result is Ok) {
      _changed = true;
      state = change(state);
    }
    return result;
  }
}

final displaySettingsProvider =
    NotifierProvider<DisplaySettingsController, DisplaySettings>(
      DisplaySettingsController.new,
    );
