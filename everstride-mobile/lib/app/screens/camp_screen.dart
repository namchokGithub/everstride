import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/result.dart';
import '../../core/utils/format_number.dart';
import '../../features/health/data/repositories/health_repository_impl.dart';
import '../../features/health/presentation/controllers/health_availability_controller.dart';
import '../../features/health/presentation/controllers/health_permission_controller.dart';
import '../../features/health/presentation/controllers/health_sync_controller.dart';
import '../../features/health/presentation/controllers/steps_controller.dart';
import '../../features/player/domain/repositories/player_repository.dart';
import '../../features/player/presentation/controllers/player_controller.dart';
import '../theme/cozy_colors.dart';
import '../theme/cozy_text.dart';
import '../ui/cozy_button.dart';
import '../ui/cozy_panel.dart';
import '../ui/cozy_progress_bar.dart';
import '../ui/game_art.dart';
import '../ui/scene_scaffold.dart';
import '../ui/stat_pill.dart';

const _dailyStepGoal = 10000;

/// Player state once it has loaded, otherwise null.
final _loadedPlayerProvider = Provider<PlayerState?>(
  (ref) => switch (ref.watch(playerControllerProvider)?.value) {
    Ok(:final value) => value,
    _ => null,
  },
);

/// Steps can sync only with permission, and only after the player has loaded.
/// On a new install, loading credits the steps already stored as rewarded. A
/// sync that finished first would have those steps credited twice.
final _canSyncProvider = Provider<bool>((ref) {
  final granted = switch (ref.watch(healthPermissionControllerProvider)) {
    AsyncData(value: Ok(value: true)) => true,
    _ => false,
  };
  return granted && ref.watch(_loadedPlayerProvider) != null;
});

class CampScreen extends ConsumerStatefulWidget {
  const CampScreen({super.key});

  @override
  ConsumerState<CampScreen> createState() => _CampScreenState();
}

class _CampScreenState extends ConsumerState<CampScreen> {
  late final AppLifecycleListener _lifecycle;
  ProviderSubscription<bool>? _firstSync;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncWhenReady();
    });
  }

  /// Syncs once, as soon as syncing is possible.
  void _syncWhenReady() {
    _firstSync?.close();
    _firstSync = ref.listenManual(_canSyncProvider, (_, canSync) {
      if (!canSync) return;
      // Deferred, because this callback can run while providers update.
      scheduleMicrotask(() {
        if (!mounted || _firstSync == null) return;
        _firstSync?.close();
        _firstSync = null;
        unawaited(ref.read(healthSyncControllerProvider.notifier).sync());
      });
    }, fireImmediately: true);
  }

  /// The player may have installed Health Connect, changed its permission, or
  /// walked while the app was in the background.
  Future<void> _onResume() async {
    ref.invalidate(healthConnectAvailabilityProvider);
    await ref.read(healthPermissionControllerProvider.notifier).refresh();
    if (mounted) _syncWhenReady();
  }

  @override
  void dispose() {
    _firstSync?.close();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SceneScaffold(
    scene: GameArt.sceneCamp,
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 20).clamp(0, double.infinity),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                children: [
                  _StatusBar(),
                  SizedBox(height: 12),
                  _StepsArea(),
                  SizedBox(height: 24),
                ],
              ),
              Column(
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 322),
                    child: CozyButton(
                      label: 'Adventure',
                      leading: const ArtImage.icon(
                        GameArt.icCompass,
                        size: 44,
                        fallbackColor: CozyColors.gold,
                      ),
                      showChevron: true,
                      minHeight: 80,
                      onPressed: () => context.push('/adventure'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _CampNavigation(),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _StatusBar extends ConsumerWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(_loadedPlayerProvider);
    final level = _LevelPill(player: player);
    final energy = StatPill(
      art: GameArt.icEnergy,
      label: 'Energy',
      value: player == null ? '-' : formatThousands(player.energy),
    );
    final gold = StatPill(
      art: GameArt.icGold,
      label: 'Gold',
      value: player == null ? '-' : formatThousands(player.gold),
    );
    final settings = CozyRoundButton(
      icon: Icons.settings,
      tooltip: 'Settings',
      onPressed: () => context.push('/settings'),
    );
    const gap = SizedBox(width: 8);

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth >= 380 && textScale <= 1.1) {
          return Row(
            children: [
              Expanded(child: level),
              gap,
              energy,
              gap,
              gold,
              gap,
              settings,
            ],
          );
        }
        // Small screens and large text need a second row.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: level),
                gap,
                settings,
              ],
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [energy, gold]),
          ],
        );
      },
    );
  }
}

class _LevelPill extends StatelessWidget {
  const _LevelPill({required this.player});

  final PlayerState? player;

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    final player = this.player;
    final expToNext = PlayerState.expToNextLevel(player?.level ?? 1);
    return CozyPanel(
      radius: 28,
      padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
            ),
            child: const ClipOval(child: ArtImage(GameArt.avatar)),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lv. ${player?.level ?? '-'}',
                  maxLines: 1,
                  style: CozyText.supporting.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                CozyProgressBar(
                  value: player == null ? 0 : player.exp / expToNext,
                  semanticLabel: 'EXP to next level',
                  height: 10,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The step counter, or the reason it cannot show steps.
class _StepsArea extends ConsumerWidget {
  const _StepsArea();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = switch (ref
        .watch(healthConnectAvailabilityProvider)
        .value) {
      null => null,
      Ok(:final value) => value,
      Err() => false,
    };
    if (available == false) {
      return _HealthNotice(
        message:
            "Health Connect isn't available on this device. Steps can't be "
            "read until it's installed and up to date.",
        action: 'Install or update',
        onPressed: () =>
            ref.read(healthRepositoryProvider).promptInstallOrUpdate(),
      );
    }

    final permission = ref.watch(healthPermissionControllerProvider);
    if (permission case AsyncData(value: Ok(value: false))) {
      return _HealthNotice(
        message: "Steps can't be read without Health Connect permission.",
        action: 'Allow step access',
        onPressed: () => ref
            .read(healthPermissionControllerProvider.notifier)
            .requestPermission(),
      );
    }
    return const _StepCounter();
  }
}

class _HealthNotice extends StatelessWidget {
  const _HealthNotice({
    required this.message,
    required this.action,
    required this.onPressed,
  });

  final String message;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CozyPanel(
    child: Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: CozyText.body.copyWith(color: CozyColors.of(context).ink),
        ),
        const SizedBox(height: 12),
        CozyButton(label: action, minHeight: 56, onPressed: onPressed),
      ],
    ),
  );
}

class _StepCounter extends ConsumerWidget {
  const _StepCounter();

  static const _shadow = [Shadow(color: Color(0xB32A1B36), blurRadius: 8)];

  Future<void> _sync(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(healthSyncControllerProvider.notifier).sync();
    if (!context.mounted) return;
    final message = switch (ref.read(healthSyncControllerProvider)) {
      AsyncData(value: Ok(:final value))
          when value.totalNewRewardableSteps > 0 =>
        '+${formatThousands(value.totalNewRewardableSteps)} steps synced',
      AsyncData(value: Ok()) => 'Steps are up to date',
      // The counter itself shows errors.
      _ => null,
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final steps = switch (ref.watch(todayStepsProvider).value) {
      Ok(:final value) => value,
      _ => null,
    };
    final sync = ref.watch(healthSyncControllerProvider);
    final syncing = sync?.isLoading ?? false;
    final failed = switch (sync) {
      AsyncData(value: Err()) || AsyncError() => true,
      _ => false,
    };
    final canSync = ref.watch(_canSyncProvider) && !syncing;
    final count = steps == null ? '-' : formatThousands(steps);
    final goal = formatThousands(_dailyStepGoal);
    final white = CozyColors.onPrimary;

    return DecoratedBox(
      // Keeps white text readable over a bright sky.
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(60)),
        boxShadow: [BoxShadow(color: Color(0x662A1B36), blurRadius: 40)],
      ),
      child: Tooltip(
        message: 'Sync now',
        child: Semantics(
          button: true,
          enabled: canSync,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: canSync ? () => _sync(context, ref) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox.square(
                            dimension: 44,
                            child: syncing
                                ? Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: CircularProgressIndicator(
                                      color: white,
                                      semanticsLabel: 'Syncing steps',
                                    ),
                                  )
                                : ArtImage.icon(
                                    GameArt.icSteps,
                                    size: 44,
                                    fallbackColor: white,
                                  ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            count,
                            style: CozyText.stepCount.copyWith(
                              color: white,
                              shadows: _shadow,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '/ $goal steps',
                      style: CozyText.body.copyWith(
                        color: white,
                        shadows: _shadow,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 226,
                      child: CozyProgressBar(
                        value: (steps ?? 0) / _dailyStepGoal,
                        semanticLabel: 'Daily step goal',
                        height: 20,
                      ),
                    ),
                    if (failed) ...[
                      const SizedBox(height: 8),
                      Text(
                        "Steps didn't sync. Tap to try again.",
                        textAlign: TextAlign.center,
                        style: CozyText.supporting.copyWith(
                          color: white,
                          shadows: _shadow,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CampNavigation extends StatelessWidget {
  const _CampNavigation();

  static const _items = [
    (art: GameArt.navCamp, label: 'Camp', path: null),
    (art: GameArt.navAdventure, label: 'Adventure', path: '/adventure'),
    (art: GameArt.navJournal, label: 'Journal', path: '/journal'),
    (art: GameArt.navCharacter, label: 'Character', path: '/character'),
  ];

  @override
  Widget build(BuildContext context) {
    final ink = CozyColors.of(context).ink;
    return CozyPanel(
      padding: const EdgeInsets.all(8),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          children: [
            for (final (:art, :label, :path) in _items)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: path == null,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: path == null ? null : () => context.push(path),
                    child: Ink(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: path == null
                            ? CozyColors.primaryTop.withValues(alpha: 0.18)
                            : null,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          ArtImage.icon(art, size: 44),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label,
                              style: CozyText.supporting.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
