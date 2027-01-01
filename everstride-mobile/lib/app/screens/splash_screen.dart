import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/result.dart';
import '../../features/settings/data/repositories/app_settings_repository_impl.dart';
import '../theme/cozy_colors.dart';
import '../theme/cozy_text.dart';
import '../ui/cozy_divider.dart';
import '../ui/game_art.dart';
import '../ui/scene_scaffold.dart';

String resolveSplashDestination({required bool onboardingCompleted}) {
  return onboardingCompleted ? '/home' : '/onboarding';
}

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolve());
  }

  Future<void> _resolve() async {
    final result = await ref
        .read(appSettingsRepositoryProvider)
        .getOnboardingCompleted();
    final onboardingCompleted = switch (result) {
      Ok(:final value) => value,
      Err() => false,
    };
    if (!mounted) return;
    context.go(
      resolveSplashDestination(onboardingCompleted: onboardingCompleted),
    );
  }

  @override
  Widget build(BuildContext context) => SceneScaffold(
    scene: GameArt.sceneSplash,
    child: Column(
      children: [
        const Spacer(),
        const ArtImage(GameArt.logo, width: 300, height: 260),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'Every step shapes your journey.',
            textAlign: TextAlign.center,
            style: CozyText.section.copyWith(color: CozyColors.light.ink),
          ),
        ),
        const SizedBox(height: 12),
        const CozyDivider(),
        const Spacer(flex: 4),
      ],
    ),
  );
}
