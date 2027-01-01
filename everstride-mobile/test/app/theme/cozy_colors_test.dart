import 'dart:math';

import 'package:everstride/app/theme/cozy_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  for (final (mode, c) in [
    ('light', CozyColors.light),
    ('dark', CozyColors.dark),
  ]) {
    test('$mode text colors reach 4.5:1 on their backgrounds', () {
      final pairs = {
        'ink on surface': (c.ink, c.surface),
        'ink on panel': (c.ink, c.panel),
        'inkMuted on surface': (c.inkMuted, c.surface),
        'inkMuted on panel': (c.inkMuted, c.panel),
        'danger on dangerPanel': (c.danger, c.dangerPanel),
        'danger on surface': (c.danger, c.surface),
        'onPrimary on primaryTop': (
          CozyColors.onPrimary,
          CozyColors.primaryTop,
        ),
        'onPrimary on primaryBottom': (
          CozyColors.onPrimary,
          CozyColors.primaryBottom,
        ),
        'onGold on gold': (CozyColors.onGold, CozyColors.gold),
      };
      for (final MapEntry(key: name, value: (text, background))
          in pairs.entries) {
        expect(
          _contrast(text, background),
          greaterThanOrEqualTo(4.5),
          reason: name,
        );
      }
    });
  }
}
