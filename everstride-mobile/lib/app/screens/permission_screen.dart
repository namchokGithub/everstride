import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/health/presentation/controllers/health_permission_controller.dart';
import '../../features/settings/data/repositories/app_settings_repository_impl.dart';
import '../theme/cozy_colors.dart';
import '../theme/cozy_text.dart';
import '../ui/cozy_button.dart';
import '../ui/cozy_divider.dart';
import '../ui/game_art.dart';
import '../ui/scene_scaffold.dart';

class PermissionScreen extends ConsumerWidget {
  const PermissionScreen({super.key});

  Future<void> _continue(BuildContext context, WidgetRef ref) async {
    await ref.read(appSettingsRepositoryProvider).setOnboardingCompleted(true);
    if (context.mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permission = ref.watch(healthPermissionControllerProvider);
    final requesting = permission?.isLoading ?? false;

    final colors = CozyColors.of(context);

    return CozyScaffold(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 48).clamp(0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    const ArtImage(
                      GameArt.permissionLink,
                      width: 240,
                      height: 240,
                    ),
                    const SizedBox(height: 24),
                    Semantics(
                      header: true,
                      child: Text(
                        'Connect\nYour Activity',
                        textAlign: TextAlign.center,
                        style: CozyText.title.copyWith(color: colors.ink),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Use step data for gameplay.',
                      textAlign: TextAlign.center,
                      style: CozyText.body.copyWith(color: colors.ink),
                    ),
                    const SizedBox(height: 32),
                    const CozyDivider(),
                    const SizedBox(height: 32),
                  ],
                ),
                Column(
                  children: [
                    CozyButton(
                      label: 'Continue',
                      busy: requesting,
                      minHeight: 72,
                      onPressed: () async {
                        await ref
                            .read(healthPermissionControllerProvider.notifier)
                            .requestPermission();
                        if (!context.mounted) return;
                        await _continue(context, ref);
                      },
                    ),
                    const SizedBox(height: 16),
                    CozyButton(
                      label: 'Not now',
                      variant: CozyButtonVariant.secondary,
                      onPressed: requesting
                          ? null
                          : () => _continue(context, ref),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
