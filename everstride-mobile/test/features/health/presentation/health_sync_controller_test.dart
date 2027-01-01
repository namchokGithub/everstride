import 'dart:async';

import 'package:everstride/core/errors/result.dart';
import 'package:everstride/core/metrics/metrics_recorder.dart';
import 'package:everstride/features/health/domain/usecases/sync_health_data_usecase.dart';
import 'package:everstride/features/health/presentation/controllers/health_sync_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _SlowSync implements SyncHealthDataUseCase {
  final completer = Completer<Result<SyncResult>>();
  int calls = 0;

  @override
  Future<Result<SyncResult>> call({DateTime? now}) {
    calls++;
    return completer.future;
  }
}

class _NoMetrics implements MetricsRecorder {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  test('a second sync during the first does not run again', () async {
    final useCase = _SlowSync();
    final container = ProviderContainer(
      overrides: [
        syncHealthDataUseCaseProvider.overrideWithValue(useCase),
        metricsRecorderProvider.overrideWithValue(_NoMetrics()),
      ],
    );
    addTearDown(container.dispose);
    final controller = container.read(healthSyncControllerProvider.notifier);

    final first = controller.sync();
    final second = controller.sync();
    useCase.completer.complete(
      const Ok(SyncResult(totalNewRewardableSteps: 500, days: [])),
    );
    await Future.wait([first, second]);
    expect(useCase.calls, 1);

    await controller.sync();
    expect(useCase.calls, 2);
  });
}
