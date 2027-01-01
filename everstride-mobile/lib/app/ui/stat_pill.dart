import 'package:flutter/material.dart';

import '../theme/cozy_colors.dart';
import '../theme/cozy_text.dart';
import 'cozy_panel.dart';
import 'game_art.dart';

/// Icon and value, such as Energy or Gold.
class StatPill extends StatelessWidget {
  const StatPill({
    super.key,
    required this.art,
    required this.label,
    required this.value,
  });

  final GameArt art;

  /// Read by screen readers only, because the pill shows just the picture.
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value',
    excludeSemantics: true,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: CozyPanel(
        radius: 22,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ArtImage.icon(art),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                value,
                style: CozyText.section.copyWith(
                  color: CozyColors.of(context).ink,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
