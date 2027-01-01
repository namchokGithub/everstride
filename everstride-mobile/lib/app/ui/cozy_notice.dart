import 'package:flutter/material.dart';

import '../theme/cozy_colors.dart';
import '../theme/cozy_text.dart';
import 'cozy_button.dart';
import 'game_art.dart';

/// Dialog with one message and one button that closes it.
Future<void> showCozyNotice(
  BuildContext context, {
  required GameArt art,
  required String title,
  required String message,
}) => showDialog<void>(
  context: context,
  builder: (context) {
    final colors = CozyColors.of(context);
    return AlertDialog(
      scrollable: true,
      backgroundColor: colors.panel,
      surfaceTintColor: Colors.transparent,
      icon: ArtImage.icon(art, size: 48),
      title: Text(title, style: CozyText.title.copyWith(color: colors.ink)),
      content: Text(
        message,
        textAlign: TextAlign.center,
        style: CozyText.body.copyWith(color: colors.ink),
      ),
      actions: [
        CozyButton(
          label: 'Got it',
          minHeight: 56,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  },
);
