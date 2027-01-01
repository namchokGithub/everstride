import 'package:everstride/app/theme/app_theme.dart';
import 'package:everstride/core/errors/result.dart';
import 'package:everstride/features/health/data/repositories/health_repository_impl.dart';
import 'package:everstride/features/journal/presentation/screens/journal_screen.dart';
import 'package:everstride/features/quest/domain/entities/quest_instance.dart';
import 'package:everstride/features/quest/domain/entities/quest_definition.dart';
import 'package:everstride/features/quest/presentation/controllers/quest_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/camp_fakes.dart';

final _claimableQuest = QuestInstance(
  id: 'today-walker',
  questId: 'daily_steps_1000',
  date: DateTime(2026, 9, 12),
  objectiveType: QuestObjectiveType.dailySteps,
  target: 1000,
  progress: 1000,
  expReward: 10,
  goldReward: 5,
  status: QuestStatus.claimable,
);

final _allQuestStates = [
  for (final status in QuestStatus.values)
    _claimableQuest.copyWith(progress: 3420, status: status),
];

class _SuccessfulQuestController extends QuestController {
  @override
  AsyncValue<Result<List<QuestInstance>>>? build() =>
      AsyncData(Ok([_claimableQuest]));

  @override
  Future<Result<bool>> claim(QuestInstance instance) async => const Ok(true);
}

class _FailingQuestController extends QuestController {
  @override
  AsyncValue<Result<List<QuestInstance>>>? build() =>
      AsyncData(Ok([_claimableQuest]));

  @override
  Future<Result<bool>> claim(QuestInstance instance) async =>
      const Err(Failure('Quest could not be claimed'));
}

class _AllStatesQuestController extends QuestController {
  @override
  AsyncValue<Result<List<QuestInstance>>>? build() =>
      AsyncData(Ok(_allQuestStates));
}

class _BrokenQuestController extends QuestController {
  @override
  AsyncValue<Result<List<QuestInstance>>>? build() =>
      const AsyncData(Err(Failure('nope')));
}

Future<void> pumpJournal(
  WidgetTester tester,
  QuestController Function() controller, {
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        questControllerProvider.overrideWith(controller),
        healthRepositoryProvider.overrideWithValue(FakeHealthRepository()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const JournalScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('claimable Quest offers Claim and confirms it', (tester) async {
    final container = ProviderContainer(
      overrides: [
        questControllerProvider.overrideWith(_SuccessfulQuestController.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: JournalScreen()),
      ),
    );

    await tester.tap(find.text('Claim'));
    await tester.pump();
    expect(find.text('Claimed! +10 EXP, +5 Gold'), findsOneWidget);
  });

  testWidgets('failed Quest claim keeps the failure feedback', (tester) async {
    final container = ProviderContainer(
      overrides: [
        questControllerProvider.overrideWith(_FailingQuestController.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: JournalScreen()),
      ),
    );

    await tester.tap(find.text('Claim'));
    await tester.pump();

    expect(find.text('Quest could not be claimed'), findsOneWidget);
  });

  testWidgets('every Quest status is shown and announced', (tester) async {
    final semantics = tester.ensureSemantics();
    final container = ProviderContainer(
      overrides: [
        questControllerProvider.overrideWith(_AllStatesQuestController.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: JournalScreen()),
      ),
    );

    expect(find.bySemanticsLabel('In progress'), findsOneWidget);
    expect(find.text('Claim'), findsOneWidget);
    expect(find.bySemanticsLabel('Claimed'), findsOneWidget);
    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('3,420 / 1,000'), findsNWidgets(4));
    semantics.dispose();
  });

  testWidgets('Activity shows steps and lets the player pick a date', (
    tester,
  ) async {
    await pumpJournal(tester, _SuccessfulQuestController.new);
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('3,420 steps'), findsOneWidget);
    expect(find.text('Claim'), findsNothing);

    await tester.tap(find.text('Pick a date'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  testWidgets('a failed load offers a retry', (tester) async {
    await pumpJournal(tester, _BrokenQuestController.new);
    expect(find.text("Today's Quests didn't load."), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('fits 360 x 640 at 200% text size', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpJournal(tester, _AllStatesQuestController.new, textScale: 2);
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
