import 'package:everstride/core/errors/result.dart';
import 'package:everstride/features/auth/presentation/controllers/player_cloud_sync_controller.dart';
import 'package:everstride/features/health/domain/repositories/health_repository.dart';
import 'package:everstride/features/health/domain/usecases/sync_health_data_usecase.dart';
import 'package:everstride/features/health/presentation/controllers/health_sync_controller.dart';
import 'package:everstride/features/player/domain/repositories/player_repository.dart';
import 'package:everstride/features/player/presentation/controllers/player_controller.dart';
import 'package:everstride/features/quest/domain/entities/quest_instance.dart';
import 'package:everstride/features/quest/presentation/controllers/quest_controller.dart';
import 'package:everstride/features/settings/domain/entities/display_settings.dart';
import 'package:everstride/features/settings/domain/repositories/app_settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FakeHealthRepository implements HealthRepository {
  FakeHealthRepository({this.available = true, this.granted = true});

  bool available;
  bool granted;
  int steps = 3420;
  int requestCount = 0;

  @override
  Future<Result<bool>> isAvailable() async => Ok(available);
  @override
  Future<Result<bool>> promptInstallOrUpdate() async => const Ok(true);
  @override
  Future<Result<bool>> hasPermission() async => Ok(granted);
  @override
  Future<Result<bool>> requestPermissions() async {
    requestCount++;
    return Ok(granted);
  }

  @override
  Future<Result<int>> getTodaySteps() async => Ok(steps);
  @override
  Future<Result<int>> getStepsForDate(DateTime date) async => Ok(steps);
}

/// Counts syncs instead of running them.
class FakeHealthSyncController extends HealthSyncController {
  int syncCount = 0;
  Result<SyncResult> result = const Ok(
    SyncResult(totalNewRewardableSteps: 0, days: []),
  );

  @override
  AsyncValue<Result<SyncResult>>? build() => null;

  @override
  Future<void> sync() async {
    syncCount++;
    state = const AsyncValue.loading();
    await Future<void>.value();
    state = AsyncData(result);
  }
}

const testPlayer = PlayerState(
  level: 2,
  exp: 145,
  energy: 143,
  gold: 71,
  pendingSteps: 0,
);

class FakePlayerController extends PlayerController {
  FakePlayerController({this.initial = testPlayer});

  final PlayerState? initial;

  @override
  AsyncValue<Result<PlayerState>>? build() {
    final player = initial;
    return player == null ? null : AsyncData(Ok(player));
  }

  void finishLoading() => state = const AsyncData(Ok(testPlayer));
}

class FakeQuestController extends QuestController {
  @override
  AsyncValue<Result<List<QuestInstance>>>? build() => const AsyncData(Ok([]));
}

class FakeCloudSyncController extends PlayerCloudSyncController {
  @override
  CloudBackupStatus build() => const CloudBackupStatus.unavailable();
}

class FakeSettingsRepository implements AppSettingsRepository {
  bool completed = false;
  String? linkedUserId;
  DisplaySettings display = const DisplaySettings();
  bool failWrites = false;

  @override
  Future<Result<bool>> getOnboardingCompleted() async => Ok(completed);
  @override
  Future<Result<bool>> setOnboardingCompleted(bool value) async {
    completed = value;
    return const Ok(true);
  }

  @override
  Future<Result<String?>> getLinkedCloudUserId() async => Ok(linkedUserId);
  @override
  Future<Result<bool>> setLinkedCloudUserId(String? userId) async {
    linkedUserId = userId;
    return const Ok(true);
  }

  @override
  Future<Result<DisplaySettings>> getDisplaySettings() async => Ok(display);
  @override
  Future<Result<bool>> setDailyStepGoal(int goal) =>
      _write(display.copyWith(dailyStepGoal: goal));
  @override
  Future<Result<bool>> setThemeMode(AppThemeMode mode) =>
      _write(display.copyWith(themeMode: mode));

  Future<Result<bool>> _write(DisplaySettings value) async {
    if (failWrites) return const Err(Failure('Not saved'));
    display = value;
    return const Ok(true);
  }
}
