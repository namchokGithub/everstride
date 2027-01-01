import 'package:flutter/material.dart';

import '../theme/cozy_colors.dart';
import '../theme/cozy_text.dart';
import 'cozy_button.dart';

/// Round back button with a centered title.
class CozyHeader extends StatelessWidget {
  const CozyHeader({super.key, required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      CozyRoundButton(
        icon: Icons.arrow_back,
        tooltip: 'Back',
        onPressed: onBack,
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: CozyText.title.copyWith(color: CozyColors.of(context).ink),
            ),
          ),
        ),
      ),
      // Balances the back button so the title stays centered.
      const SizedBox(width: 48),
    ],
  );
}
