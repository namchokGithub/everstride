import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_button.dart';
import '../../../../app/ui/game_art.dart';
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
    final colors = CozyColors.of(context);
    final date = MaterialLocalizations.of(context)
        .formatFullDate(ref.watch(selectedDateProvider));
    final steps = switch (ref.watch(stepsForSelectedDateProvider).value) {
      null => 'Loading steps…',
      Ok(:final value) => '${formatThousands(value)} steps',
      Err() => "Steps aren't available",
    };
    return Column(
      children: [
        const ArtImage.icon(GameArt.icSteps, size: 48),
        const SizedBox(height: 8),
        Text(
          steps,
          textAlign: TextAlign.center,
          style: CozyText.title.copyWith(color: colors.ink),
        ),
        Text(
          date,
          textAlign: TextAlign.center,
          style: CozyText.body.copyWith(color: colors.inkMuted),
        ),
        const SizedBox(height: 16),
        CozyButton(
          label: 'Pick a date',
          variant: CozyButtonVariant.secondary,
          minHeight: 56,
          leading: Icon(Icons.calendar_today_outlined, color: colors.ink),
          onPressed: () => _pickDate(context, ref),
        ),
      ],
    );
  }
}
