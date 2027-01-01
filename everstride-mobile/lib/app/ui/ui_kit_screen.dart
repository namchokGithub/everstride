import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/cozy_colors.dart';
import '../theme/cozy_text.dart';
import 'cozy_button.dart';
import 'cozy_header.dart';
import 'cozy_panel.dart';
import 'cozy_progress_bar.dart';
import 'cozy_segmented.dart';
import 'game_art.dart';
import 'scene_scaffold.dart';
import 'stat_pill.dart';

/// Debug-only gallery. Open it with `flutter run --route=/ui-kit`.
class UiKitScreen extends StatefulWidget {
  const UiKitScreen({super.key});

  @override
  State<UiKitScreen> createState() => _UiKitScreenState();
}

enum _Mode { light, dark, scene }

class _UiKitScreenState extends State<UiKitScreen> {
  var _mode = _Mode.light;
  var _difficulty = 'Easy';

  @override
  Widget build(BuildContext context) {
    final gallery = Builder(builder: _gallery);
    return switch (_mode) {
      _Mode.scene => SceneScaffold(scene: GameArt.sceneCamp, child: gallery),
      _Mode.light || _Mode.dark => Theme(
        data: _mode == _Mode.dark ? AppTheme.dark : AppTheme.light,
        child: CozyScaffold(child: gallery),
      ),
    };
  }

  Widget _gallery(BuildContext context) {
    final colors = CozyColors.of(context);
    const gap = SizedBox(height: 16);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CozyHeader(
          title: 'UI kit',
          onBack: () => Navigator.of(context).maybePop(),
        ),
        gap,
        CozySegmented<_Mode>(
          options: [
            for (final mode in _Mode.values) (value: mode, label: mode.name),
          ],
          selected: _mode,
          onChanged: (mode) => setState(() => _mode = mode),
        ),
        gap,
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatPill(art: GameArt.icEnergy, label: 'Energy', value: '143'),
            StatPill(art: GameArt.icGold, label: 'Gold', value: '71'),
            StatPill(art: GameArt.icExp, label: 'EXP', value: '25'),
          ],
        ),
        gap,
        const CozyProgressBar(value: 0.34, semanticLabel: 'Steps today'),
        gap,
        CozySegmented<String>(
          options: [
            for (final label in ['Easy', 'Normal', 'Hard'])
              (value: label, label: label),
          ],
          selected: _difficulty,
          onChanged: (value) => setState(() => _difficulty = value),
        ),
        gap,
        CozyPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '3,420',
                style: CozyText.stepCount.copyWith(color: colors.ink),
              ),
              Text(
                'Greenwood Trail',
                style: CozyText.title.copyWith(color: colors.ink),
              ),
              Text(
                'Rewards',
                style: CozyText.section.copyWith(color: colors.ink),
              ),
              Text(
                'A peaceful path through the forest.',
                style: CozyText.body.copyWith(color: colors.ink),
              ),
              Text(
                '3,420 / 10,000 steps',
                style: CozyText.supporting.copyWith(color: colors.inkMuted),
              ),
            ],
          ),
        ),
        gap,
        CozyButton(
          label: 'Adventure',
          leading: const ArtImage.icon(
            GameArt.icCompass,
            size: 40,
            fallbackColor: CozyColors.gold,
          ),
          showChevron: true,
          minHeight: 80,
          onPressed: () {},
        ),
        gap,
        CozyButton(label: 'Begin · 10 Energy', busy: true, onPressed: () {}),
        gap,
        const CozyButton(label: 'Disabled', onPressed: null),
        gap,
        CozyButton(
          label: 'Not now',
          variant: CozyButtonVariant.secondary,
          onPressed: () {},
        ),
        gap,
        CozyButton(
          label: 'Sign Out',
          variant: CozyButtonVariant.danger,
          leading: Icon(Icons.logout, color: colors.danger),
          onPressed: () {},
        ),
        gap,
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final art in GameArt.values)
              if (art.fallbackIcon != null) ArtImage.icon(art, size: 40),
          ],
        ),
      ],
    );
  }
}
