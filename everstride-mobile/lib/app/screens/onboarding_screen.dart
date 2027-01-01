import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/cozy_colors.dart';
import '../theme/cozy_text.dart';
import '../ui/cozy_button.dart';
import '../ui/cozy_divider.dart';
import '../ui/game_art.dart';
import '../ui/scene_scaffold.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    (
      scene: GameArt.sceneOnboarding1,
      headline: 'Real Steps.\nReal Adventures.',
    ),
    (scene: GameArt.sceneOnboarding2, headline: 'Explore\ngentle trails.'),
    (scene: GameArt.sceneOnboarding3, headline: 'Grow with\nevery step.'),
  ];

  var _page = 0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      PageView(
        onPageChanged: (page) => setState(() => _page = page),
        children: [
          for (final (:scene, :headline) in _pages)
            SceneScaffold(
              scene: scene,
              child: SingleChildScrollView(
                // Leaves room for the dots and the button below.
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 160),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        headline,
                        textAlign: TextAlign.center,
                        style: CozyText.title.copyWith(
                          color: CozyColors.light.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const CozyDivider(),
                  ],
                ),
              ),
            ),
        ],
      ),
      Positioned(
        left: 24,
        right: 24,
        bottom: 0,
        child: SafeArea(
          minimum: const EdgeInsets.only(bottom: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PageDots(count: _pages.length, current: _page),
              const SizedBox(height: 16),
              CozyButton(
                label: 'Get Started',
                showChevron: true,
                minHeight: 72,
                onPressed: () => context.go('/permission'),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Page ${current + 1} of $count',
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == current
                  ? CozyColors.primaryBottom
                  : CozyColors.light.panel,
              border: Border.all(
                color: i == current
                    ? CozyColors.light.panelBorder
                    : CozyColors.light.inkMuted,
              ),
            ),
          ),
      ],
    ),
  );
}
