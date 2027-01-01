import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/cozy_colors.dart';
import 'game_art.dart';

/// Full-screen picture with [child] inside the safe area. Scenes show daylight
/// art, so they use the light colors even in dark mode.
class SceneScaffold extends StatelessWidget {
  const SceneScaffold({super.key, required this.scene, required this.child});

  final GameArt scene;
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(extensions: const [CozyColors.light]),
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            ArtImage(scene, fit: BoxFit.cover),
            SafeArea(child: child),
          ],
        ),
      ),
    ),
  );
}

/// Plain cream screen, or its dark version, with [child] inside the safe area.
class CozyScaffold extends StatelessWidget {
  const CozyScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: Theme.of(context).brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark,
    child: Scaffold(
      backgroundColor: CozyColors.of(context).surface,
      body: SafeArea(child: child),
    ),
  );
}
