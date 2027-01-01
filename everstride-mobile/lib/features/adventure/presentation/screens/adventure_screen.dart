import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_button.dart';
import '../../../../app/ui/cozy_header.dart';
import '../../../../app/ui/cozy_notice.dart';
import '../../../../app/ui/cozy_segmented.dart';
import '../../../../app/ui/game_art.dart';
import '../../../../app/ui/scene_scaffold.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/metrics/metrics_recorder.dart';
import '../../../player/domain/repositories/player_repository.dart';
import '../../../player/presentation/controllers/player_controller.dart';
import '../../../quest/presentation/controllers/quest_controller.dart';
import '../../domain/adventure_catalog.dart';
import '../../domain/entities/adventure.dart';
import '../models/adventure_result.dart';
import '../widgets/reward_tile.dart';
import '../widgets/trail_supplies_picker.dart';

class AdventureScreen extends ConsumerStatefulWidget {
  const AdventureScreen({super.key});

  @override
  ConsumerState<AdventureScreen> createState() => _AdventureScreenState();
}

class _AdventureScreenState extends ConsumerState<AdventureScreen> {
  static const _adventure = greenwoodTrail;
  static const _trailSuppliesCost = 30;
  static const _trailSuppliesMultiplier = 1.5;
  String _selectedDifficultyId = greenwoodTrail.defaultDifficultyId;
  var _isStarting = false;
  var _useTrailSupplies = false;

  AdventureDifficulty get _selectedDifficulty =>
      _adventure.difficultyById(_selectedDifficultyId);

  Future<void> _startAdventure() async {
    if (_isStarting) return;

    final difficulty = _selectedDifficulty;
    final playerBefore = switch (ref.read(playerControllerProvider)?.value) {
      Ok(:final value) => value,
      _ => null,
    };
    if (playerBefore == null) return;

    final requestedExp = _useTrailSupplies
        ? (difficulty.expReward * _trailSuppliesMultiplier).floor()
        : difficulty.expReward;
    final requestedGold = _useTrailSupplies
        ? (difficulty.goldReward * _trailSuppliesMultiplier).floor()
        : difficulty.goldReward;
    final requestedGoldCost = _useTrailSupplies ? _trailSuppliesCost : 0;
    if (playerBefore.energy < difficulty.energyCost) {
      _recordPreflightRejection(
        difficulty: difficulty,
        playerBefore: playerBefore,
        expReward: requestedExp,
        goldReward: requestedGold,
        additionalGoldCost: requestedGoldCost,
        outcome: 'insufficient_energy',
      );
      setState(() => _isStarting = true);
      await _showInsufficientEnergyDialog(difficulty, playerBefore.energy);
      if (mounted) setState(() => _isStarting = false);
      return;
    }

    final applySupplies =
        _useTrailSupplies && playerBefore.gold >= _trailSuppliesCost;
    if (_useTrailSupplies && !applySupplies) {
      _recordPreflightRejection(
        difficulty: difficulty,
        playerBefore: playerBefore,
        expReward: requestedExp,
        goldReward: requestedGold,
        additionalGoldCost: requestedGoldCost,
        outcome: 'insufficient_gold',
      );
      setState(() => _isStarting = true);
      await _showInsufficientGoldDialog(playerBefore.gold);
      if (mounted) setState(() => _isStarting = false);
      return;
    }
    final expReward = applySupplies
        ? (difficulty.expReward * _trailSuppliesMultiplier).floor()
        : difficulty.expReward;
    final goldReward = applySupplies
        ? (difficulty.goldReward * _trailSuppliesMultiplier).floor()
        : difficulty.goldReward;
    final goldCost = applySupplies ? _trailSuppliesCost : 0;

    setState(() => _isStarting = true);
    final result = await ref
        .read(playerControllerProvider.notifier)
        .spendOnAdventure(
          adventureId: _adventure.id,
          difficultyId: difficulty.id,
          suppliesSelected: _useTrailSupplies,
          energyCost: difficulty.energyCost,
          expReward: expReward,
          goldReward: goldReward,
          additionalGoldCost: goldCost,
        );
    if (!mounted) return;
    setState(() => _isStarting = false);

    switch (result) {
      case Ok(:final value):
        setState(() => _useTrailSupplies = false);
        unawaited(
          ref
              .read(questControllerProvider.notifier)
              .recordAdventureCompletion(),
        );
        // The scene is decorative, so reduced motion goes straight to the result.
        context.push(
          MediaQuery.disableAnimationsOf(context)
              ? '/adventure-result'
              : '/adventure-progress',
          extra: AdventureResult(
            adventureName: _adventure.name,
            difficultyLabel: difficulty.label,
            energySpent: difficulty.energyCost,
            expGained: expReward,
            goldGained: goldReward,
            levelBefore: playerBefore.level,
            playerAfter: value,
            goldSpentOnSupplies: goldCost,
          ),
        );
      case Err(:final failure):
        if (failure.message == 'Not enough energy') {
          await _showInsufficientEnergyDialog(difficulty, playerBefore.energy);
        } else if (failure.message == 'Not enough Gold') {
          await _showInsufficientGoldDialog(playerBefore.gold);
        } else {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(failure.message)));
        }
    }
  }

  void _recordPreflightRejection({
    required AdventureDifficulty difficulty,
    required PlayerState playerBefore,
    required int expReward,
    required int goldReward,
    required int additionalGoldCost,
    required String outcome,
  }) {
    ref
        .read(metricsRecorderProvider)
        .record(
          eventType: 'adventure_attempt',
          buildPayload: () => {
            'adventureId': _adventure.id,
            'difficultyId': difficulty.id,
            'suppliesSelected': _useTrailSupplies,
            'outcome': outcome,
            'energyCost': difficulty.energyCost,
            'expReward': expReward,
            'goldReward': goldReward,
            'additionalGoldCost': additionalGoldCost,
            'energyBeforeObserved': playerBefore.energy,
            'energyAfter': null,
            'energySpent': 0,
            'expGranted': 0,
            'goldGranted': 0,
            'goldSpent': 0,
          },
        );
  }

  Future<void> _showInsufficientGoldDialog(int currentGold) => showCozyNotice(
    context,
    art: GameArt.icGold,
    title: 'Not enough Gold',
    message:
        'Trail Supplies cost $_trailSuppliesCost Gold. You have $currentGold.',
  );

  Future<void> _showInsufficientEnergyDialog(
    AdventureDifficulty difficulty,
    int currentEnergy,
  ) => showCozyNotice(
    context,
    art: GameArt.icEnergy,
    title: 'Not enough Energy',
    message:
        '${_adventure.name} (${difficulty.label}) costs ${difficulty.energyCost} Energy. '
        'You have $currentEnergy. Walk a little more to earn Energy, then try again.',
  );

  @override
  Widget build(BuildContext context) {
    final difficulty = _selectedDifficulty;
    final player = switch (ref.watch(playerControllerProvider)?.value) {
      Ok(:final value) => value,
      _ => null,
    };
    final gold = player?.gold;
    final applySupplies =
        _useTrailSupplies && gold != null && gold >= _trailSuppliesCost;
    final displayedExp = applySupplies
        ? (difficulty.expReward * _trailSuppliesMultiplier).floor()
        : difficulty.expReward;
    final displayedGold = applySupplies
        ? (difficulty.goldReward * _trailSuppliesMultiplier).floor()
        : difficulty.goldReward;
    final colors = CozyColors.of(context);
    final sectionStyle = CozyText.section.copyWith(color: colors.ink);

    return CozyScaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CozyHeader(title: 'Adventure', onBack: () => context.pop()),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: const ArtImage(
                GameArt.cardGreenwood,
                height: 192,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const ArtImage.icon(GameArt.icLeaf, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _adventure.name,
                        style: CozyText.title.copyWith(color: colors.ink),
                      ),
                      Text(
                        _adventure.description,
                        style: CozyText.body.copyWith(color: colors.ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CozySegmented<String>(
              options: [
                for (final option in _adventure.difficultyOptions)
                  (value: option.id, label: option.label),
              ],
              selected: _selectedDifficultyId,
              onChanged: (id) => setState(() => _selectedDifficultyId = id),
            ),
            const SizedBox(height: 20),
            Text('Rewards', style: sectionStyle),
            const SizedBox(height: 8),
            RewardTiles(exp: displayedExp, gold: displayedGold),
            const SizedBox(height: 20),
            Text.rich(
              TextSpan(
                text: 'Trail Supplies ',
                children: [
                  TextSpan(
                    text: '(Optional)',
                    style: CozyText.body.copyWith(color: colors.ink),
                  ),
                ],
              ),
              style: sectionStyle,
            ),
            const SizedBox(height: 8),
            TrailSuppliesPicker(
              cost: _trailSuppliesCost,
              gold: gold,
              selected: applySupplies,
              onChanged: (value) => setState(() => _useTrailSupplies = value),
            ),
            const SizedBox(height: 24),
            CozyButton(
              label: 'Begin · ${difficulty.energyCost} Energy',
              leading: const ArtImage.icon(
                GameArt.icEnergy,
                size: 32,
                fallbackColor: CozyColors.gold,
              ),
              busy: _isStarting,
              minHeight: 76,
              onPressed: _startAdventure,
            ),
          ],
        ),
      ),
    );
  }
}
