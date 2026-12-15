import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smiley_painter/main.dart';

void main() {
  test('Mood selects the three automatic color bands', () {
    expect(const FaceConfig(mood: 0.2).faceColor, const Color(0xFF8CCCEF));
    expect(const FaceConfig(mood: 0.5).faceColor, const Color(0xFFFFD46B));
    expect(const FaceConfig(mood: 0.9).faceColor, const Color(0xFFFFB94F));
  });

  test('Painter compares every drawing input', () {
    const original = FaceConfig();
    const painter = SmileyPainter(config: original);
    expect(
      painter.shouldRepaint(const SmileyPainter(config: FaceConfig())),
      isFalse,
    );
    for (final changed in [
      original.copyWith(mood: 0.2),
      original.copyWith(eyeScale: 1.2),
      original.copyWith(eyeSpread: 0.4),
      original.copyWith(blush: false),
      original.copyWith(color: Colors.pink),
      original.copyWith(face: FaceType.sleepy),
      original.copyWith(accessories: {Accessory.hat}),
    ]) {
      expect(SmileyPainter(config: changed).shouldRepaint(painter), isTrue);
    }
  });

  testWidgets('Gallery, gestures and undo update the drawing', (tester) async {
    await tester.pumpWidget(const SmileyApp());
    final stage = find.byKey(const ValueKey('drawing-stage'));
    FaceConfig current() =>
        tester
                .widget<CustomPaint>(
                  find.byWidgetPredicate(
                    (w) => w is CustomPaint && w.painter is SmileyPainter,
                  ),
                )
                .painter
            is SmileyPainter
        ? (tester
                      .widget<CustomPaint>(
                        find.byWidgetPredicate(
                          (w) => w is CustomPaint && w.painter is SmileyPainter,
                        ),
                      )
                      .painter!
                  as SmileyPainter)
              .config
        : throw StateError('Painter missing');

    expect(current().face, FaceType.classic);
    await tester.tap(stage);
    await tester.pumpAndSettle();
    expect(current().face, FaceType.sleepy);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(current().face, FaceType.classic);
    await tester.longPress(stage);
    await tester.pumpAndSettle();
    expect(current().color, isNotNull);
    await tester.tap(find.text('Surprised'));
    await tester.pumpAndSettle();
    expect(current().face, FaceType.surprised);
  });

  testWidgets('Controls fit portrait and landscape viewports', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final size in [const Size(390, 800), const Size(800, 390)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const SmileyApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('drawing-stage')), findsOneWidget);
    }
  });
}
