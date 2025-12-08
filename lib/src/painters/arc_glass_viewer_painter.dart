import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:arc_glass/src/models/detection_range.dart';
import 'package:arc_glass/src/models/distance_info.dart';
import 'package:arc_glass/src/models/view_context.dart';

/// Arc Glass 뷰를 그리는 CustomPainter
///
/// 부채꼴 형태의 거리 센서 데이터를 시각화합니다.
/// - 중심점에서 방사형으로 섹션을 나눠 각 섹션의 거리 정보 표시
/// - 감지 범위 영역 표시 (전체 범위 + A/B 개별 범위)
/// - 거리에 따라 색상 그라데이션 적용 (빨강 → 보라)
class ArcGlassViewerPainter extends CustomPainter {
  ArcGlassViewerPainter(
    this.viewContext,
    this.arcTotalAngle,
    this.arcSectionCount,
    this.maxDistance,
    this.detectionRange,
    this.distanceInfos,
    this.detectionRangeA,
    this.detectionRangeB,
    this.bgColor,
  );

  /// 뷰의 중심점과 확대/축소 배율을 관리하는 컨텍스트
  final ValueNotifier<ViewContext> viewContext;

  /// 전체 부채꼴 각도
  final double arcTotalAngle;

  /// 부채꼴을 나누는 섹션 개수 (가본 16개)
  final int arcSectionCount;

  /// 최대 감지 거리 (m 단위, 기본값 15m)
  final int maxDistance;

  /// 전체 감지 대상 거리 범위 [시작거리, 종료거리]
  final List<int> detectionRange;

  /// 각 섹션별 거리 정보 (length = arcSectionCount)
  final List<DistanceInfo> distanceInfos;

  /// A 타입 감지 범위 (섹션별, length = arcSectionCount)
  final List<DetectionRange> detectionRangeA;

  /// B 타입 감지 범위 (섹션별, length = arcSectionCount)
  final List<DetectionRange> detectionRangeB;

  /// 배경 색상
  final Color bgColor;

  @override
  void paint(Canvas canvas, Size size) {
    // 중심점 기준 zoom 적용
    canvas.save();
    canvas.translate(
      viewContext.value.canvasCenter.dx,
      viewContext.value.canvasCenter.dy,
    );
    canvas.scale(viewContext.value.scale);
    canvas.translate(
      -viewContext.value.canvasCenter.dx,
      -viewContext.value.canvasCenter.dy,
    );

    // 기본 계산
    final center = viewContext.value.canvasCenter;
    final startAngle = 90 - (arcTotalAngle / 2);
    final sectionAngle = arcTotalAngle / arcSectionCount;
    final displayMaxDistance = size.height * 2 / 3;

    int startDistance = 0;
    int endDistance = 15;
    if (detectionRange.length == 2) {
      startDistance = detectionRange[0];
      endDistance = detectionRange[1];
    }

    // 섹션 구분선
    for (var i = 0; i <= arcSectionCount; i++) {
      var currentAngle = (startAngle + (i * sectionAngle)) * math.pi / 180;

      Offset endPoint = Offset(
        center.dx + math.cos(currentAngle) * displayMaxDistance,
        center.dy - math.sin(currentAngle) * displayMaxDistance,
      );
      canvas.drawLine(
        center,
        endPoint,
        Paint()
          ..color = Colors.white.withAlpha(150)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    // 섹션별 데이터 표시
    for (var i = 0; i < arcSectionCount; i++) {
      var currentAngle = (startAngle + (i * sectionAngle)) * math.pi / 180;
      var nextAngle = (startAngle + ((i + 1) * sectionAngle)) * math.pi / 180;
      var distanceRate = (distanceInfos[i].distance / maxDistance);

      // 전체 감지 범위 영역
      {
        Offset detectionRangePt0 = Offset(
          center.dx +
              math.cos(currentAngle) *
                  (displayMaxDistance * (startDistance / maxDistance)),
          center.dy -
              math.sin(currentAngle) *
                  (displayMaxDistance * (startDistance / maxDistance)),
        );
        Offset detectionRangePt1 = Offset(
          center.dx +
              math.cos(currentAngle) *
                  (displayMaxDistance * (endDistance / maxDistance)),
          center.dy -
              math.sin(currentAngle) *
                  (displayMaxDistance * (endDistance / maxDistance)),
        );
        Offset detectionRangePt2 = Offset(
          center.dx +
              math.cos(nextAngle) *
                  (displayMaxDistance * (endDistance / maxDistance)),
          center.dy -
              math.sin(nextAngle) *
                  (displayMaxDistance * (endDistance / maxDistance)),
        );
        Offset detectionRangePt3 = Offset(
          center.dx +
              math.cos(nextAngle) *
                  (displayMaxDistance * (startDistance / maxDistance)),
          center.dy -
              math.sin(nextAngle) *
                  (displayMaxDistance * (startDistance / maxDistance)),
        );

        canvas.drawPath(
          Path()
            ..moveTo(detectionRangePt0.dx, detectionRangePt0.dy)
            ..lineTo(detectionRangePt1.dx, detectionRangePt1.dy)
            ..lineTo(detectionRangePt2.dx, detectionRangePt2.dy)
            ..lineTo(detectionRangePt3.dx, detectionRangePt3.dy)
            ..close(),
          Paint()
            ..color = Colors.white.withAlpha(50)
            ..style = PaintingStyle.fill,
        );
      }

      // 거리 그리드
      for (var j = 1; j < maxDistance; j++) {
        Offset gridPt0 = Offset(
          center.dx +
              math.cos(currentAngle) * (displayMaxDistance * (j / maxDistance)),
          center.dy -
              math.sin(currentAngle) * (displayMaxDistance * (j / maxDistance)),
        );
        Offset gridPt1 = Offset(
          center.dx +
              math.cos(nextAngle) * (displayMaxDistance * (j / maxDistance)),
          center.dy -
              math.sin(nextAngle) * (displayMaxDistance * (j / maxDistance)),
        );
        canvas.drawLine(
          gridPt0,
          gridPt1,
          Paint()
            ..color = Colors.white.withAlpha(30)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }

      // A/B 감지 범위 영역
      {
        for (var (index, range) in [
          detectionRangeA[i],
          detectionRangeB[i],
        ].indexed) {
          double stDistance = range.startDistance;
          double endDistance = range.endDistance;

          Offset detectionRangePt0 = Offset(
            center.dx +
                math.cos(currentAngle) *
                    (displayMaxDistance * (stDistance / maxDistance)),
            center.dy -
                math.sin(currentAngle) *
                    (displayMaxDistance * (stDistance / maxDistance)),
          );
          Offset detectionRangePt1 = Offset(
            center.dx +
                math.cos(currentAngle) *
                    (displayMaxDistance * (endDistance / maxDistance)),
            center.dy -
                math.sin(currentAngle) *
                    (displayMaxDistance * (endDistance / maxDistance)),
          );
          Offset detectionRangePt2 = Offset(
            center.dx +
                math.cos(nextAngle) *
                    (displayMaxDistance * (endDistance / maxDistance)),
            center.dy -
                math.sin(nextAngle) *
                    (displayMaxDistance * (endDistance / maxDistance)),
          );
          Offset detectionRangePt3 = Offset(
            center.dx +
                math.cos(nextAngle) *
                    (displayMaxDistance * (stDistance / maxDistance)),
            center.dy -
                math.sin(nextAngle) *
                    (displayMaxDistance * (stDistance / maxDistance)),
          );

          canvas.drawPath(
            Path()
              ..moveTo(detectionRangePt0.dx, detectionRangePt0.dy)
              ..lineTo(detectionRangePt1.dx, detectionRangePt1.dy)
              ..lineTo(detectionRangePt2.dx, detectionRangePt2.dy)
              ..lineTo(detectionRangePt3.dx, detectionRangePt3.dy)
              ..close(),
            Paint()
              ..color = index == 0 ? Color(0x645AABB2) : Color(0x643988A9)
              ..style = PaintingStyle.fill,
          );
        }
      }

      // 거리 데이터 라인 (색상 그라데이션: 빨강 → 보라)
      if (distanceInfos[i].distance == 0) {
        continue;
      }

      final hue = distanceRate * 270; // 0° 빨강 ~ 270° 보라
      final lineColor = HSLColor.fromAHSL(1.0, hue, 1.0, 0.5).toColor();

      Offset startPoint = Offset(
        center.dx + math.cos(currentAngle) * distanceRate * displayMaxDistance,
        center.dy - math.sin(currentAngle) * distanceRate * displayMaxDistance,
      );

      Offset endPoint = Offset(
        center.dx + math.cos(nextAngle) * distanceRate * displayMaxDistance,
        center.dy - math.sin(nextAngle) * distanceRate * displayMaxDistance,
      );

      canvas.drawLine(
        startPoint,
        endPoint,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
      );
    }

    // 중심점
    final pointPaint = Paint()
      ..color = Color.fromARGB(
        (bgColor.a * 255).round(),
        (255 * (1 - bgColor.r)).round(),
        (255 * (1 - bgColor.g)).round(),
        (255 * (1 - bgColor.b)).round(),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, displayMaxDistance / 100, pointPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(ArcGlassViewerPainter oldDelegate) {
    return oldDelegate.viewContext.value != viewContext.value ||
        oldDelegate.arcTotalAngle != arcTotalAngle ||
        oldDelegate.arcSectionCount != arcSectionCount ||
        oldDelegate.maxDistance != maxDistance ||
        oldDelegate.distanceInfos != distanceInfos ||
        oldDelegate.detectionRangeA != detectionRangeA ||
        oldDelegate.detectionRangeB != detectionRangeB;
  }
}
