import '../../../../core/errors/result.dart';
import '../entities/display_settings.dart';

/// Reads and writes the single local app-settings row.
abstract class AppSettingsRepository {
  Future<Result<bool>> getOnboardingCompleted();
  Future<Result<bool>> setOnboardingCompleted(bool value);
  Future<Result<String?>> getLinkedCloudUserId();
  Future<Result<bool>> setLinkedCloudUserId(String? userId);
  Future<Result<DisplaySettings>> getDisplaySettings();
  Future<Result<bool>> setDailyStepGoal(int goal);
  Future<Result<bool>> setThemeMode(AppThemeMode mode);
}
