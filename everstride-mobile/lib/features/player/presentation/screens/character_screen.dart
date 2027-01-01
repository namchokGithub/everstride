import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_header.dart';
import '../../../../app/ui/cozy_panel.dart';
import '../../../../app/ui/cozy_progress_bar.dart';
import '../../../../app/ui/game_art.dart';
import '../../../../app/ui/scene_scaffold.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/format_number.dart';
import '../../domain/repositories/player_repository.dart';
import '../controllers/player_controller.dart';

class CharacterScreen extends ConsumerWidget {
  const CharacterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = switch (ref.watch(playerControllerProvider)?.value) {
      Ok(:final value) => value,
      _ => null,
    };
    return SceneScaffold(
      scene: GameArt.sceneCharacter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            CozyHeader(title: 'Character', onBack: () => context.pop()),
            const SizedBox(height: 16),
            // Sits on the right, so the character on the left stays visible.
            SizedBox(
              width: MediaQuery.textScalerOf(context)
                  .scale(156)
                  .clamp(156, 280),
              child: _StatsPanel(player: player),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsPanel extends StatelessWidget {
  const _StatsPanel({required this.player});

  final PlayerState? player;

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    final player = this.player;
    final expToNext = PlayerState.expToNextLevel(player?.level ?? 1);
    final divider = Divider(height: 24, color: colors.track);
    return CozyPanel(
      child: Column(
        children: [
          Text(
            'Lv. ${player?.level ?? '-'}',
            style: CozyText.button.copyWith(color: colors.ink),
          ),
          const SizedBox(height: 8),
          CozyProgressBar(
            value: player == null ? 0 : player.exp / expToNext,
            semanticLabel: 'EXP to next level',
            height: 18,
          ),
          const SizedBox(height: 4),
          Text(
            player == null
                ? 'EXP -'
                : 'EXP ${formatThousands(player.exp)} / ${formatThousands(expToNext)}',
            textAlign: TextAlign.center,
            style: CozyText.supporting.copyWith(color: colors.ink),
          ),
          divider,
          _Stat(art: GameArt.icEnergy, label: 'Energy', value: player?.energy),
          divider,
          _Stat(art: GameArt.icGold, label: 'Gold', value: player?.gold),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.art, required this.label, required this.value});

  final GameArt art;
  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final text = value == null ? '-' : formatThousands(value);
    return Semantics(
      label: '$label: $text',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ArtImage.icon(art, size: 32),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              text,
              style: CozyText.button.copyWith(
                color: CozyColors.of(context).ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
