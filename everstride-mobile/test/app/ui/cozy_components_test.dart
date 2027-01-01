import 'package:everstride/app/theme/app_theme.dart';
import 'package:everstride/app/theme/cozy_colors.dart';
import 'package:everstride/app/ui/cozy_button.dart';
import 'package:everstride/app/ui/cozy_segmented.dart';
import 'package:everstride/app/ui/game_art.dart';
import 'package:everstride/app/ui/scene_scaffold.dart';
import 'package:everstride/app/ui/stat_pill.dart';
import 'package:everstride/app/ui/ui_kit_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? AppTheme.light,
  home: Scaffold(body: child),
);

/// An asset path that never exists, so the tests keep passing when real art
/// arrives.
class _EmptyBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key == 'lib/assets/bg.png') return rootBundle.load(key);
    if (key == 'AssetManifest.bin') return rootBundle.load(key);
    throw FlutterError('Unable to load asset: "$key".');
  }
}

Future<void> _settleImages(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump();
}

void main() {
  testWidgets('missing art shows its fallback', (tester) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _EmptyBundle(),
        child: _app(
          const Column(
            children: [
              ArtImage.icon(GameArt.icEnergy),
              ArtImage(GameArt.cardGreenwood, width: 100, height: 50),
            ],
          ),
        ),
      ),
    );
    await _settleImages(tester);

    expect(find.byIcon(Icons.bolt), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'lib/assets/bg.png',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('segmented control exposes and changes the selection', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    String? changedTo;
    await tester.pumpWidget(
      _app(
        CozySegmented<String>(
          options: const [
            (value: 'easy', label: 'Easy'),
            (value: 'hard', label: 'Hard'),
          ],
          selected: 'easy',
          onChanged: (value) => changedTo = value,
        ),
      ),
    );

    expect(
      tester.getSemantics(find.text('Easy')),
      isSemantics(label: 'Easy', isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('Hard')),
      isSemantics(label: 'Hard', isButton: true, isSelected: false),
    );
    await tester.tap(find.text('Hard'));
    expect(changedTo, 'hard');
    semantics.dispose();
  });

  testWidgets('busy and disabled buttons ignore taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            CozyButton(label: 'Go', onPressed: () => taps++),
            CozyButton(label: 'Busy', busy: true, onPressed: () => taps++),
            const CozyButton(label: 'Off', onPressed: null),
          ],
        ),
      ),
    );

    for (final label in ['Busy', 'Off', 'Go']) {
      await tester.tap(find.text(label));
    }
    expect(taps, 1);
  });

  testWidgets('stat pill reads its label and value together', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const Center(
          child: StatPill(art: GameArt.icEnergy, label: 'Energy', value: '143'),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Energy: 143'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('scenes keep the light colors in dark mode', (tester) async {
    late CozyColors colors;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: SceneScaffold(
          scene: GameArt.sceneCamp,
          child: Builder(
            builder: (context) {
              colors = CozyColors.of(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(colors, CozyColors.light);
  });

  testWidgets('every component fits 360 x 640 at 200% text size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const UiKitScreen(),
      ),
    );
    // The gallery is lazy, so scroll through it to lay out every component.
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pump();
    }
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
