import 'package:flutter/material.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_panel.dart';
import '../../../../app/ui/game_art.dart';

/// Trail Supplies is one purchase. The three pictures show what the bundle
/// holds, so they are selected together.
class TrailSuppliesPicker extends StatelessWidget {
  const TrailSuppliesPicker({
    super.key,
    required this.cost,
    required this.gold,
    required this.selected,
    required this.onChanged,
  });

  final int cost;

  /// Null while the player loads.
  final int? gold;
  final bool selected;
  final ValueChanged<bool> onChanged;

  static const _items = [
    GameArt.supplyPotion,
    GameArt.supplyPouch,
    GameArt.supplyRiceball,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    final gold = this.gold;
    final enabled = gold != null && gold >= cost;
    final description = gold == null || enabled
        ? '$cost Gold for 50% more EXP and Gold'
        : 'Need $cost Gold. You have $gold.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Use Trail Supplies. $description',
          checked: selected,
          enabled: enabled,
          child: Opacity(
            opacity: enabled ? 1 : 0.5,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: enabled ? () => onChanged(!selected) : null,
                child: Row(
                  children: [
                    for (final (index, art) in _items.indexed) ...[
                      if (index > 0) const SizedBox(width: 12),
                      Expanded(
                        child: _SupplyTile(art: art, selected: selected),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Part of the control's label above.
        ExcludeSemantics(
          child: Text(
            description,
            style: CozyText.supporting.copyWith(color: colors.inkMuted),
          ),
        ),
      ],
    );
  }
}

class _SupplyTile extends StatelessWidget {
  const _SupplyTile({required this.art, required this.selected});

  final GameArt art;
  final bool selected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 88,
    child: Stack(
      fit: StackFit.expand,
      children: [
        CozyPanel(
          radius: 20,
          padding: const EdgeInsets.all(14),
          child: ArtImage(art),
        ),
        if (selected) ...[
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: CozyColors.primaryTop, width: 3),
            ),
          ),
          const Positioned(
            top: 6,
            right: 6,
            child: Icon(
              Icons.check_circle,
              size: 22,
              color: CozyColors.primaryTop,
            ),
          ),
        ],
      ],
    ),
  );
}
