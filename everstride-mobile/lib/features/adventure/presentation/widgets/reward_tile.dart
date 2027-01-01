import 'package:flutter/material.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_panel.dart';
import '../../../../app/ui/game_art.dart';

/// EXP and Gold side by side, before and after a run.
class RewardTiles extends StatelessWidget {
  const RewardTiles({super.key, required this.exp, required this.gold});

  final int exp;
  final int gold;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _RewardTile(art: GameArt.icExp, label: 'EXP', value: exp),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _RewardTile(art: GameArt.icGold, label: 'Gold', value: gold),
      ),
    ],
  );
}

class _RewardTile extends StatelessWidget {
  const _RewardTile({
    required this.art,
    required this.label,
    required this.value,
  });

  final GameArt art;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value',
    excludeSemantics: true,
    child: CozyPanel(
      radius: 20,
      padding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              ArtImage.icon(art, size: 40),
              const SizedBox(width: 12),
              Text(
                '$value',
                style: CozyText.title.copyWith(
                  color: CozyColors.of(context).ink,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
