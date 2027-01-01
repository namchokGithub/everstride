import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_button.dart';
import '../../../../app/ui/cozy_header.dart';
import '../../../../app/ui/cozy_panel.dart';
import '../../../../app/ui/cozy_segmented.dart';
import '../../../../app/ui/game_art.dart';
import '../../../../app/ui/scene_scaffold.dart';
import '../../../../core/errors/result.dart';
import '../../../quest/domain/entities/quest_instance.dart';
import '../../../quest/domain/quest_catalog.dart';
import '../../../quest/presentation/controllers/quest_controller.dart';
import '../widgets/daily_steps_tile.dart';
import '../widgets/quest_row.dart';

enum _JournalTab { quests, activity }

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  var _tab = _JournalTab.quests;

  @override
  Widget build(BuildContext context) => CozyScaffold(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CozyHeader(title: 'Journal', onBack: () => context.pop()),
          const SizedBox(height: 8),
          const ArtImage(GameArt.journalBook, height: 160),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CozySegmented<_JournalTab>(
              options: const [
                (value: _JournalTab.quests, label: 'Quests'),
                (value: _JournalTab.activity, label: 'Activity'),
              ],
              selected: _tab,
              onChanged: (tab) => setState(() => _tab = tab),
            ),
          ),
          const SizedBox(height: 12),
          _Parchment(
            child: switch (_tab) {
              _JournalTab.quests => const _QuestList(),
              _JournalTab.activity => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: DailyStepsTile(),
              ),
            },
          ),
        ],
      ),
    ),
  );
}

/// Page with a decorated corner on each side.
class _Parchment extends StatelessWidget {
  const _Parchment({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      SizedBox(
        width: double.infinity,
        child: CozyPanel(
          radius: 12,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: child,
        ),
      ),
      for (final (index, corner) in const [
        Alignment.topLeft,
        Alignment.topRight,
        Alignment.bottomRight,
        Alignment.bottomLeft,
      ].indexed)
        Positioned.fill(
          child: IgnorePointer(
            child: Align(
              alignment: corner,
              child: RotatedBox(
                quarterTurns: index,
                child: const ArtImage.icon(
                  GameArt.frameCorner,
                  size: 20,
                  fallbackColor: Color(0xFFD9A441),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _QuestList extends ConsumerWidget {
  const _QuestList();

  static int _sortOrder(QuestInstance instance) => dailyQuestCatalog
      .firstWhere((quest) => quest.id == instance.questId)
      .sortOrder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = CozyColors.of(context);
    final state = ref.watch(questControllerProvider);
    final failed = switch (state) {
      AsyncData(value: Err()) || AsyncError() => true,
      _ => false,
    };
    final quests = switch (state?.value) {
      Ok(:final value) => [
        ...value,
      ]..sort((a, b) => _sortOrder(a).compareTo(_sortOrder(b))),
      _ => null,
    };
    if (quests == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Text(
              failed
                  ? "Today's Quests didn't load."
                  : "Gathering today's Quests…",
              textAlign: TextAlign.center,
              style: CozyText.body.copyWith(color: colors.ink),
            ),
            if (failed) ...[
              const SizedBox(height: 12),
              CozyButton(
                label: 'Try again',
                variant: CozyButtonVariant.secondary,
                minHeight: 56,
                onPressed: () => ref.invalidate(questControllerProvider),
              ),
            ],
          ],
        ),
      );
    }
    return Column(
      children: [
        for (final (index, quest) in quests.indexed) ...[
          if (index > 0) Divider(height: 1, color: colors.track),
          QuestRow(instance: quest),
        ],
      ],
    );
  }
}
