import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_button.dart';
import '../../../../app/ui/cozy_panel.dart';
import '../../../../app/ui/cozy_progress_bar.dart';
import '../../../../app/ui/fill_scroll_view.dart';
import '../../../../app/ui/game_art.dart';
import '../../../../app/ui/scene_scaffold.dart';
import '../../../../app/ui/stat_pill.dart';
import '../models/adventure_result.dart';

/// Short scene between Begin and the result. The run is already saved when
/// this opens, so leaving early or closing the app loses nothing.
class AdventureProgressScreen extends StatefulWidget {
  const AdventureProgressScreen({super.key, required this.result});

  static const duration = Duration(milliseconds: 2500);

  final AdventureResult result;

  @override
  State<AdventureProgressScreen> createState() =>
      _AdventureProgressScreenState();
}

class _AdventureProgressScreenState extends State<AdventureProgressScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;
  var _finished = false;

  @override
  void initState() {
    super.initState();
    _progress =
        AnimationController(
            vsync: this,
            duration: AdventureProgressScreen.duration,
          )
          ..addStatusListener((status) {
            if (status.isCompleted) _showResult();
          })
          ..forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  /// The timer, Skip, and both back controls end here. Only the first counts.
  void _showResult() {
    if (_finished || !mounted) return;
    _finished = true;
    context.pushReplacement('/adventure-result', extra: widget.result);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _showResult();
    },
    child: SceneScaffold(
      scene: GameArt.sceneExploring,
      child: FillScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CozyRoundButton(
                    icon: Icons.arrow_back,
                    tooltip: 'Skip to result',
                    onPressed: _showResult,
                  ),
                  Flexible(
                    child: StatPill(
                      art: GameArt.icEnergy,
                      label: 'Energy',
                      value: '${widget.result.playerAfter.energy}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              CozyPanel(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ArtImage.icon(GameArt.icLeaf, size: 28),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.result.adventureName,
                        style: CozyText.section.copyWith(
                          color: CozyColors.light.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
          Column(
            children: [
              CozyPanel(
                radius: 40,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const ArtImage.icon(GameArt.icSteps, size: 28),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              'Exploring…',
                              style: CozyText.button.copyWith(
                                color: CozyColors.light.ink,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AnimatedBuilder(
                      animation: _progress,
                      builder: (context, _) => CozyProgressBar(
                        value: _progress.value,
                        semanticLabel: 'Adventure progress',
                        height: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 242),
                child: CozyButton(
                  label: 'Skip',
                  variant: CozyButtonVariant.secondary,
                  minHeight: 48,
                  onPressed: _showResult,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
