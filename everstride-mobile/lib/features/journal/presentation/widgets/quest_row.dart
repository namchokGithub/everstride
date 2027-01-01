import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_button.dart';
import '../../../../app/ui/cozy_progress_bar.dart';
import '../../../../app/ui/game_art.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/format_number.dart';
import '../../../quest/domain/entities/quest_definition.dart';
import '../../../quest/domain/entities/quest_instance.dart';
import '../../../quest/domain/quest_catalog.dart';
import '../../../quest/presentation/controllers/quest_controller.dart';

class QuestRow extends ConsumerWidget {
  const QuestRow({super.key, required this.instance});

  final QuestInstance instance;

  Future<void> _claim(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(questControllerProvider.notifier)
        .claim(instance);
    if (!context.mounted) return;
    final message = switch (result) {
      Ok() =>
        'Claimed! +${instance.expReward} EXP, +${instance.goldReward} Gold',
      Err(:final failure) => failure.message,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = CozyColors.of(context);
    final definition = dailyQuestCatalog.firstWhere(
      (quest) => quest.id == instance.questId,
    );
    final expired = instance.status == QuestStatus.expired;
    final supporting = CozyText.supporting.copyWith(color: colors.inkMuted);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Opacity(
            opacity: expired ? 0.5 : 1,
            child: ArtImage.icon(switch (instance.objectiveType) {
              QuestObjectiveType.dailySteps => GameArt.icSteps,
              QuestObjectiveType.adventureCompletions => GameArt.icMountain,
            }, size: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  definition.title,
                  style: CozyText.section.copyWith(
                    color: expired ? colors.inkMuted : colors.ink,
                  ),
                ),
                Text(
                  '${formatThousands(instance.progress)} / ${formatThousands(instance.target)}',
                  style: CozyText.supporting.copyWith(color: colors.ink),
                ),
                const SizedBox(height: 4),
                CozyProgressBar(
                  value: instance.progress / instance.target,
                  semanticLabel: 'Quest progress',
                ),
                const SizedBox(height: 4),
                Text(
                  '+${instance.expReward} EXP, +${instance.goldReward} Gold',
                  style: supporting,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          switch (instance.status) {
            QuestStatus.inProgress => Semantics(
              label: 'In progress',
              child: _StatusCircle(border: colors.inkMuted),
            ),
            QuestStatus.claimable => CozyButton(
              label: 'Claim',
              compact: true,
              onPressed: () => _claim(context, ref),
            ),
            QuestStatus.claimed => Semantics(
              label: 'Claimed',
              child: const _StatusCircle(
                border: Color(0xFFD9A441),
                fill: CozyColors.gold,
                icon: Icons.check,
              ),
            ),
            QuestStatus.expired => Text('Expired', style: supporting),
          },
        ],
      ),
    );
  }
}

class _StatusCircle extends StatelessWidget {
  const _StatusCircle({required this.border, this.fill, this.icon});

  final Color border;
  final Color? fill;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: fill,
      border: Border.all(color: border, width: 1.5),
    ),
    child: icon == null ? null : Icon(icon, size: 22, color: CozyColors.onGold),
  );
}
