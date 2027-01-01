import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_button.dart';
import '../../../../app/ui/cozy_panel.dart';
import '../../../../app/ui/fill_scroll_view.dart';
import '../../../../app/ui/game_art.dart';
import '../../../../app/ui/scene_scaffold.dart';
import '../models/adventure_result.dart';
import '../widgets/reward_tile.dart';

class AdventureResultScreen extends StatelessWidget {
  const AdventureResultScreen({super.key, required this.result});

  final AdventureResult result;

  @override
  Widget build(BuildContext context) => SceneScaffold(
    scene: GameArt.sceneResult,
    child: FillScrollView(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      children: [
        const _Headline(),
        Column(
          children: [
            const SizedBox(height: 24),
            if (result.leveledUp) ...[
              _LevelUpReveal(text: 'Level Up! Lv. ${result.playerAfter.level}'),
              const SizedBox(height: 16),
            ],
            RewardTiles(exp: result.expGained, gold: result.goldGained),
            if (result.usedTrailSupplies) ...[
              const SizedBox(height: 12),
              CozyPanel(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Text(
                  'Trail Supplies: -${result.goldSpentOnSupplies} Gold',
                  textAlign: TextAlign.center,
                  style: CozyText.body.copyWith(color: CozyColors.light.ink),
                ),
              ),
            ],
            const SizedBox(height: 16),
            CozyButton(
              label: 'Continue',
              showChevron: true,
              minHeight: 72,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Headline extends StatelessWidget {
  const _Headline();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const ArtImage.icon(
        GameArt.laurel,
        size: 48,
        fallbackColor: CozyColors.gold,
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Semantics(
          header: true,
          child: Text(
            'Adventure\nComplete!',
            textAlign: TextAlign.center,
            style: CozyText.title.copyWith(color: CozyColors.light.ink),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Transform.flip(
        flipX: true,
        child: const ArtImage.icon(
          GameArt.laurel,
          size: 48,
          fallbackColor: CozyColors.gold,
        ),
      ),
    ],
  );
}

class _LevelUpReveal extends StatelessWidget {
  const _LevelUpReveal({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final badge = CozyPanel(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: CozyText.button.copyWith(color: CozyColors.light.ink),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return badge;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1.0),
      duration: const Duration(milliseconds: 450),
      curve: Curves.elasticOut,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: badge,
    );
  }
}
