import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/result.dart';
import '../../data/repositories/health_repository_impl.dart';
import 'health_sync_controller.dart';

class SelectedDate extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void set(DateTime date) => state = date;
}

final selectedDateProvider = NotifierProvider<SelectedDate, DateTime>(
  SelectedDate.new,
);

final todayStepsProvider = FutureProvider<Result<int>>((ref) {
  _rereadAfterSync(ref);
  return ref.watch(healthRepositoryProvider).getTodaySteps();
});

final stepsForSelectedDateProvider = FutureProvider<Result<int>>((ref) {
  _rereadAfterSync(ref);
  final date = ref.watch(selectedDateProvider);
  return ref.watch(healthRepositoryProvider).getStepsForDate(date);
});

void _rereadAfterSync(Ref ref) {
  ref.listen(healthSyncControllerProvider, (_, next) {
    if (next is AsyncData) ref.invalidateSelf();
  });
}
