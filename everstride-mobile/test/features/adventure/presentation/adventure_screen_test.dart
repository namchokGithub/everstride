import 'dart:async';

import 'package:everstride/core/errors/result.dart';
import 'package:everstride/features/adventure/presentation/models/adventure_result.dart';
import 'package:everstride/features/adventure/presentation/screens/adventure_progress_screen.dart';
import 'package:everstride/features/adventure/presentation/screens/adventure_result_screen.dart';
import 'package:everstride/features/adventure/presentation/screens/adventure_screen.dart';
import 'package:everstride/features/adventure/presentation/widgets/trail_supplies_picker.dart';
import 'package:everstride/features/player/domain/repositories/player_repository.dart';
import 'package:everstride/features/player/presentation/controllers/player_controller.dart';
import 'package:everstride/features/quest/domain/entities/quest_instance.dart';
import 'package:everstride/features/quest/presentation/controllers/quest_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _player = PlayerState(
  level: 1,
  exp: 0,
  energy: 20,
  gold: 50,
  pendingSteps: 0,
);

class _SuccessfulPlayerController extends PlayerController {
  _SuccessfulPlayerController([this._start = _player]);

  final PlayerState _start;
  var lastEnergyCost = 0;
  var lastExpReward = 0;
  var lastGoldReward = 0;
  var lastAdditionalGoldCost = 0;
  PlayerState? lastPlayerAfter;

  @override
  AsyncValue<Result<PlayerState>>? build() => AsyncData(Ok(_start));

  @override
  Future<Result<PlayerState>> spendOnAdventure({
    required String adventureId,
    required String difficultyId,
    required bool suppliesSelected,
    required int energyCost,
    required int expReward,
    required int goldReward,
    int additionalGoldCost = 0,
  }) async {
    lastEnergyCost = energyCost;
    lastExpReward = expReward;
    lastGoldReward = goldReward;
    lastAdditionalGoldCost = additionalGoldCost;
    final playerAfter = _start.copyWith(
      energy: _start.energy - energyCost,
      exp: expReward,
      gold: _start.gold - additionalGoldCost + goldReward,
    );
    lastPlayerAfter = playerAfter;
    return Ok(playerAfter);
  }
}

class _FailingPlayerController extends PlayerController {
  @override
  AsyncValue<Result<PlayerState>>? build() => const AsyncData(Ok(_player));

  @override
  Future<Result<PlayerState>> spendOnAdventure({
    required String adventureId,
    required String difficultyId,
    required bool suppliesSelected,
    required int energyCost,
    required int expReward,
    required int goldReward,
    int additionalGoldCost = 0,
  }) async {
    return const Err(Failure('Not enough energy'));
  }
}

class _DelayedPlayerController extends PlayerController {
  var spendCallCount = 0;
  final _result = Completer<Result<PlayerState>>();

  @override
  AsyncValue<Result<PlayerState>>? build() => const AsyncData(Ok(_player));

  @override
  Future<Result<PlayerState>> spendOnAdventure({
    required String adventureId,
    required String difficultyId,
    required bool suppliesSelected,
    required int energyCost,
    required int expReward,
    required int goldReward,
    int additionalGoldCost = 0,
  }) {
    spendCallCount++;
    return _result.future;
  }

  void complete() => _result.complete(const Ok(_player));
}

class _LowGoldPlayerController extends PlayerController {
  @override
  AsyncValue<Result<PlayerState>>? build() =>
      AsyncData(Ok(_player.copyWith(gold: 10)));

  @override
  Future<Result<PlayerState>> spendOnAdventure({
    required String adventureId,
    required String difficultyId,
    required bool suppliesSelected,
    required int energyCost,
    required int expReward,
    required int goldReward,
    int additionalGoldCost = 0,
  }) async => Ok(_player.copyWith(gold: 10));
}

class _NoOpQuestController extends QuestController {
  @override
  AsyncValue<Result<List<QuestInstance>>>? build() => const AsyncData(Ok([]));

  @override
  Future<void> recordAdventureCompletion() async {}
}

final _suppliesTiles = find.descendant(
  of: find.byType(TrailSuppliesPicker),
  matching: find.byType(InkWell),
);

Widget _harness(
  ProviderContainer container, {
  MediaQueryData Function(MediaQueryData)? media,
}) {
  final router = GoRouter(
    initialLocation: '/adventure',
    routes: [
      GoRoute(
        path: '/adventure',
        builder: (context, state) => const AdventureScreen(),
      ),
      GoRoute(
        path: '/adventure-progress',
        builder: (context, state) =>
            AdventureProgressScreen(result: state.extra as AdventureResult),
      ),
      GoRoute(
        path: '/adventure-result',
        builder: (context, state) =>
            AdventureResultScreen(result: state.extra as AdventureResult),
      ),
    ],
  );
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      routerConfig: router,
      builder: (context, child) {
        final data = MediaQuery.of(context);
        return MediaQuery(data: media?.call(data) ?? data, child: child!);
      },
    ),
  );
}

void main() {
  testWidgets(
    'selecting a harder difficulty updates displayed cost and rewards',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          playerControllerProvider.overrideWith(
            _SuccessfulPlayerController.new,
          ),
          questControllerProvider.overrideWith(_NoOpQuestController.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_harness(container));

      expect(find.text('Begin · 10 Energy'), findsOneWidget);
      await tester.tap(find.text('Normal'));
      await tester.pump();
      expect(find.text('Begin · 20 Energy'), findsOneWidget);
      expect(find.text('55'), findsOneWidget);
      expect(find.text('22'), findsOneWidget);
    },
  );

  testWidgets(
    'starting a valid Adventure pushes the result screen with the real values',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          playerControllerProvider.overrideWith(
            _SuccessfulPlayerController.new,
          ),
          questControllerProvider.overrideWith(_NoOpQuestController.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_harness(container));
      await tester.tap(find.text('Normal'));
      await tester.pump();

      final startButton = find.text('Begin · 20 Energy');
      await tester.ensureVisible(startButton);
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      final controller = container.read(
        playerControllerProvider.notifier,
      ) as _SuccessfulPlayerController;
      expect(controller.lastEnergyCost, 20);
      expect(controller.lastExpReward, 55);
      expect(controller.lastGoldReward, 22);
      expect(controller.lastAdditionalGoldCost, 0);
      expect(find.byType(AdventureResultScreen), findsOneWidget);
      expect(find.text('Adventure\nComplete!'), findsOneWidget);
      expect(find.textContaining('Trail Supplies:'), findsNothing);
    },
  );

  testWidgets(
    'insufficient Energy shows an explanatory dialog and does not navigate',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          playerControllerProvider.overrideWith(_FailingPlayerController.new),
          questControllerProvider.overrideWith(_NoOpQuestController.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_harness(container));

      final startButton = find.text('Begin · 10 Energy');
      await tester.ensureVisible(startButton);
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      expect(find.text('Not enough Energy'), findsOneWidget);
      expect(find.textContaining('costs 10 Energy'), findsOneWidget);
      expect(find.byType(AdventureResultScreen), findsNothing);
    },
  );

  testWidgets('rapid Begin taps resolve at most once', (tester) async {
    final container = ProviderContainer(
      overrides: [
        playerControllerProvider.overrideWith(_DelayedPlayerController.new),
        questControllerProvider.overrideWith(_NoOpQuestController.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_harness(container));

    final startButton = find.text('Begin · 10 Energy');
    await tester.ensureVisible(startButton);
    await tester.tap(startButton);
    await tester.tap(startButton);

    final controller = container.read(
      playerControllerProvider.notifier,
    ) as _DelayedPlayerController;
    expect(controller.spendCallCount, 1);

    controller.complete();
    await tester.pumpAndSettle();
  });

  testWidgets(
    'Trail Supplies boosts rewards, deducts Gold, and appears in result',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          playerControllerProvider.overrideWith(
            _SuccessfulPlayerController.new,
          ),
          questControllerProvider.overrideWith(_NoOpQuestController.new),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(_harness(container));
      final supplies = find.byType(TrailSuppliesPicker);
      await tester.ensureVisible(supplies);
      await tester.tap(_suppliesTiles);
      await tester.pump();
      expect(find.text('37'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);
      final start = find.text('Begin · 10 Energy');
      await tester.ensureVisible(start);
      await tester.tap(start);
      await tester.pumpAndSettle();
      final controller = container.read(
        playerControllerProvider.notifier,
      ) as _SuccessfulPlayerController;
      expect(controller.lastAdditionalGoldCost, 30);
      expect(controller.lastPlayerAfter?.gold, 35);
      expect(find.text('Trail Supplies: -30 Gold'), findsOneWidget);
    },
  );

  testWidgets('Trail Supplies resets after a successful run', (tester) async {
    final container = ProviderContainer(
      overrides: [
        playerControllerProvider.overrideWith(_SuccessfulPlayerController.new),
        questControllerProvider.overrideWith(_NoOpQuestController.new),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(_harness(container));
    final supplies = find.byType(TrailSuppliesPicker);
    await tester.ensureVisible(supplies);
    await tester.tap(_suppliesTiles);
    final start = find.text('Begin · 10 Energy');
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TrailSuppliesPicker>(find.byType(TrailSuppliesPicker))
          .selected,
      isFalse,
    );
    expect(find.text('25'), findsOneWidget);
  });

  testWidgets('Trail Supplies is disabled when Gold is insufficient', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        playerControllerProvider.overrideWith(_LowGoldPlayerController.new),
        questControllerProvider.overrideWith(_NoOpQuestController.new),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(_harness(container));
    await tester.ensureVisible(_suppliesTiles);
    await tester.tap(_suppliesTiles);
    await tester.pump();
    expect(find.text('Need 30 Gold. You have 10.'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
  });

  ProviderContainer successContainer({PlayerState player = _player}) {
    final container = ProviderContainer(
      overrides: [
        playerControllerProvider.overrideWith(
          () => _SuccessfulPlayerController(player),
        ),
        questControllerProvider.overrideWith(_NoOpQuestController.new),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> begin(WidgetTester tester, int energy) async {
    final button = find.text('Begin · $energy Energy');
    await tester.ensureVisible(button);
    await tester.tap(button);
  }

  testWidgets('Hard with Trail Supplies shows 135 EXP and 54 Gold', (
    tester,
  ) async {
    final container = successContainer(player: _player.copyWith(energy: 30));
    await tester.pumpWidget(_harness(container));
    await tester.tap(find.text('Hard'));
    await tester.ensureVisible(_suppliesTiles);
    await tester.tap(_suppliesTiles);
    await tester.pump();
    expect(find.text('135'), findsOneWidget);
    expect(find.text('54'), findsOneWidget);

    await begin(tester, 30);
    await tester.pumpAndSettle();
    expect(find.byType(AdventureResultScreen), findsOneWidget);
    expect(find.text('135'), findsOneWidget);
    expect(find.text('54'), findsOneWidget);
  });

  testWidgets('progress shows Energy after the spend, then the result', (
    tester,
  ) async {
    final container = successContainer();
    await tester.pumpWidget(_harness(container));
    await begin(tester, 10);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(AdventureProgressScreen), findsOneWidget);
    expect(find.byType(AdventureResultScreen), findsNothing);
    expect(
      find.descendant(
        of: find.byType(AdventureProgressScreen),
        matching: find.text('10'),
      ),
      findsOneWidget,
    );

    await tester.pumpAndSettle();
    expect(find.byType(AdventureResultScreen), findsOneWidget);
  });

  testWidgets('Skip, back, and the timer together open one result', (
    tester,
  ) async {
    final container = successContainer();
    await tester.pumpWidget(_harness(container));
    await begin(tester, 10);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Skip'));
    await tester.tap(find.byTooltip('Skip to result'), warnIfMissed: false);
    await tester.binding.handlePopRoute();
    await tester.pump(AdventureProgressScreen.duration);
    await tester.pumpAndSettle();
    expect(find.byType(AdventureResultScreen), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(AdventureResultScreen), findsNothing);
    expect(find.byType(AdventureScreen), findsOneWidget);
  });

  testWidgets('system back during progress opens the result', (tester) async {
    final container = successContainer();
    await tester.pumpWidget(_harness(container));
    await begin(tester, 10);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AdventureResultScreen), findsOneWidget);
  });

  testWidgets('reduced motion goes straight to the result', (tester) async {
    final container = successContainer();
    await tester.pumpWidget(
      _harness(
        container,
        media: (data) => data.copyWith(disableAnimations: true),
      ),
    );
    await begin(tester, 10);
    await tester.pump();
    await tester.pump();
    expect(find.byType(AdventureProgressScreen), findsNothing);
    expect(
      find.byType(AdventureResultScreen, skipOffstage: false),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
  });

  for (final (size, scale) in [
    (const Size(360, 640), 2.0),
    (const Size(640, 360), 1.0),
  ]) {
    testWidgets('the flow fits $size at ${scale}x text', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = successContainer();
      await tester.pumpWidget(
        _harness(
          container,
          media: (data) => data.copyWith(textScaler: TextScaler.linear(scale)),
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.ensureVisible(_suppliesTiles);
      await tester.tap(_suppliesTiles);
      await tester.pump();
      await begin(tester, 10);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(AdventureProgressScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.byType(AdventureResultScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
