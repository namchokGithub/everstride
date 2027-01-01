import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_button.dart';
import '../../../../app/ui/cozy_segmented.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/format_number.dart';
import '../../domain/entities/display_settings.dart';
import '../controllers/display_settings_controller.dart';

String themeModeLabel(AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => 'System',
  AppThemeMode.light => 'Light',
  AppThemeMode.dark => 'Dark',
};

class StepGoalDialog extends ConsumerStatefulWidget {
  const StepGoalDialog({super.key});

  @override
  ConsumerState<StepGoalDialog> createState() => _StepGoalDialogState();
}

class _StepGoalDialogState extends ConsumerState<StepGoalDialog> {
  late int _goal = ref.read(displaySettingsProvider).dailyStepGoal;
  String? _error;

  void _setGoal(int goal) => setState(
    () => _goal = goal.clamp(
      DisplaySettings.minStepGoal,
      DisplaySettings.maxStepGoal,
    ),
  );

  Future<void> _save() async {
    final result = await ref
        .read(displaySettingsProvider.notifier)
        .setDailyStepGoal(_goal);
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        setState(() => _error = failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    const increment = DisplaySettings.stepGoalIncrement;
    return _SettingDialog(
      title: 'Daily step goal',
      message:
          'This changes only the bar on Camp. It does not affect Energy or '
          'rewards.',
      error: _error,
      control: Column(
        children: [
          Row(
            children: [
              CozyRoundButton(
                icon: Icons.remove,
                tooltip: 'Lower the goal',
                onPressed: _goal > DisplaySettings.minStepGoal
                    ? () => _setGoal(_goal - increment)
                    : null,
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatThousands(_goal),
                    style: CozyText.title.copyWith(color: colors.ink),
                  ),
                ),
              ),
              CozyRoundButton(
                icon: Icons.add,
                tooltip: 'Raise the goal',
                onPressed: _goal < DisplaySettings.maxStepGoal
                    ? () => _setGoal(_goal + increment)
                    : null,
              ),
            ],
          ),
          Slider(
            value: _goal.toDouble(),
            min: DisplaySettings.minStepGoal.toDouble(),
            max: DisplaySettings.maxStepGoal.toDouble(),
            divisions:
                (DisplaySettings.maxStepGoal - DisplaySettings.minStepGoal) ~/
                increment,
            semanticFormatterCallback: (value) =>
                '${formatThousands(value.round())} steps',
            onChanged: (value) => _setGoal(value.round()),
          ),
        ],
      ),
      actions: [
        CozyButton(label: 'Save', minHeight: 56, onPressed: _save),
        const SizedBox(height: 12),
        CozyButton(
          label: 'Cancel',
          variant: CozyButtonVariant.secondary,
          minHeight: 56,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// Applies each choice right away, so the player sees it behind the dialog.
class AppearanceDialog extends ConsumerStatefulWidget {
  const AppearanceDialog({super.key});

  @override
  ConsumerState<AppearanceDialog> createState() => _AppearanceDialogState();
}

class _AppearanceDialogState extends ConsumerState<AppearanceDialog> {
  String? _error;

  Future<void> _select(AppThemeMode mode) async {
    final result = await ref
        .read(displaySettingsProvider.notifier)
        .setThemeMode(mode);
    if (!mounted) return;
    setState(
      () => _error = switch (result) {
        Ok() => null,
        Err(:final failure) => failure.message,
      },
    );
  }

  @override
  Widget build(BuildContext context) => _SettingDialog(
    title: 'Appearance',
    message: 'Scenes such as Camp always use daylight colors.',
    error: _error,
    control: CozySegmented<AppThemeMode>(
      options: [
        for (final mode in AppThemeMode.values)
          (value: mode, label: themeModeLabel(mode)),
      ],
      selected: ref.watch(displaySettingsProvider).themeMode,
      onChanged: _select,
    ),
    actions: [
      CozyButton(
        label: 'Done',
        minHeight: 56,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}

class _SettingDialog extends StatelessWidget {
  const _SettingDialog({
    required this.title,
    required this.message,
    required this.control,
    required this.actions,
    this.error,
  });

  final String title;
  final String message;
  final Widget control;
  final List<Widget> actions;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    final error = this.error;
    return AlertDialog(
      scrollable: true,
      title: Text(
        title,
        textAlign: TextAlign.center,
        style: CozyText.title.copyWith(color: colors.ink),
      ),
      // The buttons are part of the content so that they scroll with it.
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          control,
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: CozyText.supporting.copyWith(color: colors.inkMuted),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(
              error,
              textAlign: TextAlign.center,
              style: CozyText.body.copyWith(color: colors.danger),
            ),
          ],
          const SizedBox(height: 20),
          ...actions,
        ],
      ),
    );
  }
}
