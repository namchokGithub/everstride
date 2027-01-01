enum AppThemeMode { system, light, dark }

/// Choices that change only what this device shows. They never affect rewards
/// and are not part of the cloud backup.
class DisplaySettings {
  const DisplaySettings({
    this.dailyStepGoal = defaultStepGoal,
    this.themeMode = AppThemeMode.system,
  });

  static const defaultStepGoal = 10000;
  static const minStepGoal = 1000;
  static const maxStepGoal = 50000;
  static const stepGoalIncrement = 500;

  final int dailyStepGoal;
  final AppThemeMode themeMode;

  DisplaySettings copyWith({int? dailyStepGoal, AppThemeMode? themeMode}) =>
      DisplaySettings(
        dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
        themeMode: themeMode ?? this.themeMode,
      );
}
