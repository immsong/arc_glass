import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arc_glass/arc_glass.dart';

void main() {
  testWidgets('ArcGlassViewer renders without error', (WidgetTester tester) async {
    final viewContext = ValueNotifier<ViewContext>(
      ViewContext(canvasCenter: const Offset(200, 200), scale: 1.0),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ArcGlassViewer(
            viewContext: viewContext,
            bgColor: Colors.black,
            maxDistance: 15,
            detectionRange: const [2, 13],
            arcTotalAngle: 100,
            arcSectionCount: 16,
            distanceInfos: List.generate(
              16,
              (index) => DistanceInfo(
                distance: index.toDouble(),
                isDetectA: index % 2 == 0,
                isDetectB: index % 2 == 1,
              ),
            ),
            detectionRangeA: List.generate(
              16,
              (index) => DetectionRange(startDistance: 2.0, endDistance: 3.0),
            ),
            detectionRangeB: List.generate(
              16,
              (index) => DetectionRange(startDistance: 5.0, endDistance: 7.0),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(ArcGlassViewer), findsOneWidget);
    // CustomPaint는 MaterialApp/Scaffold에도 있어서 여러 개 발견됨
    expect(find.byType(CustomPaint), findsWidgets);
  });

  test('ViewContext copyWith updates values correctly', () {
    final context = ViewContext(
      canvasCenter: const Offset(100, 100),
      scale: 1.0,
    );

    final updated = context.copyWith(scale: 2.0);

    expect(updated.canvasCenter, const Offset(100, 100));
    expect(updated.scale, 2.0);
  });

  test('DistanceInfo stores values correctly', () {
    final info = DistanceInfo(
      distance: 5.5,
      isDetectA: true,
      isDetectB: false,
    );

    expect(info.distance, 5.5);
    expect(info.isDetectA, true);
    expect(info.isDetectB, false);
  });

  test('DetectionRange stores values correctly', () {
    final range = DetectionRange(
      startDistance: 2.0,
      endDistance: 10.0,
    );

    expect(range.startDistance, 2.0);
    expect(range.endDistance, 10.0);
  });
}