import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/result.dart';
import '../../../../core/utils/format_number.dart';
import '../../../health/presentation/controllers/steps_controller.dart';

/// Steps for a day the player picks.
class DailyStepsTile extends ConsumerWidget {
  const DailyStepsTile({super.key});

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: ref.read(selectedDateProvider),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
    );
    if (picked != null) ref.read(selectedDateProvider.notifier).set(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(ref.watch(selectedDateProvider));
    final steps = switch (ref.watch(stepsForSelectedDateProvider).value) {
      null => 'Loading steps…',
      Ok(:final value) => '${formatThousands(value)} steps',
      Err() => "Steps aren't available",
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(date),
      subtitle: Text(steps),
      trailing: IconButton(
        tooltip: 'Pick a date',
        icon: const Icon(Icons.calendar_today_outlined),
        onPressed: () => _pickDate(context, ref),
      ),
    );
  }
}
