import 'package:flutter/material.dart';

import 'package:arc_glass/src/painters/arc_glass_viewer_painter.dart';
import 'package:arc_glass/src/models/distance_info.dart';
import 'package:arc_glass/src/models/detection_range.dart';
import 'package:arc_glass/src/models/view_context.dart';

/// Arc Glass 센서 데이터를 시각화하는 위젯
///
/// 부채꼴 형태로 거리 데이터를 표시하고 zoom in/out 버튼 제공
class ArcGlassViewer extends StatefulWidget {
  const ArcGlassViewer({
    super.key,
    required this.viewContext,
    required this.maxDistance,
    required this.detectionRange,
    required this.arcTotalAngle,
    required this.arcSectionCount,
    required this.distanceInfos,
    required this.detectionRangeA,
    required this.detectionRangeB,
    required this.bgColor,
  });

  /// 뷰의 중심점과 확대/축소 배율 관리
  final ValueNotifier<ViewContext> viewContext;

  /// 최대 감지 거리 (m 단위)
  final int maxDistance;

  /// 전체 감지 대상 거리 범위 [시작, 종료]
  final List<int> detectionRange;

  /// 부채꼴 전체 각도 (도 단위)
  final double arcTotalAngle;

  /// 부채꼴 섹션 개수
  final int arcSectionCount;

  /// 각 섹션별 거리 정보 (length = arcSectionCount)
  final List<DistanceInfo> distanceInfos;

  /// A 타입 감지 범위 (length = arcSectionCount)
  final List<DetectionRange> detectionRangeA;

  /// B 타입 감지 범위 (length = arcSectionCount)
  final List<DetectionRange> detectionRangeB;

  /// 배경 색상
  final Color bgColor;

  @override
  State<ArcGlassViewer> createState() => _ArcGlassViewerState();
}

class _ArcGlassViewerState extends State<ArcGlassViewer> {
  @override
  Widget build(BuildContext context) {
    // 데이터 길이 검증
    if (widget.distanceInfos.length != widget.arcSectionCount ||
        widget.detectionRangeA.length != widget.arcSectionCount ||
        widget.detectionRangeB.length != widget.arcSectionCount) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final center = Offset(size.width / 2, size.height * 6 / 7);

        // 화면 크기 변경 시 중심점 업데이트
        if (widget.viewContext.value.canvasCenter != center) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.viewContext.value = widget.viewContext.value.copyWith(
              canvasCenter: center,
            );
          });
        }

        return GestureDetector(
          child: Stack(
            children: [
              // Canvas 그리기 영역
              SizedBox.expand(
                child: CustomPaint(
                  painter: ArcGlassViewerPainter(
                    widget.viewContext,
                    widget.arcTotalAngle,
                    widget.arcSectionCount,
                    widget.maxDistance,
                    widget.detectionRange,
                    widget.distanceInfos,
                    widget.detectionRangeA,
                    widget.detectionRangeB,
                    widget.bgColor,
                  ),
                ),
              ),
              // Zoom 컨트롤 버튼
              SizedBox.expand(
                child: Column(
                  children: [
                    const Spacer(),
                    Row(
                      children: [
                        const Spacer(),
                        // Zoom In
                        IconButton(
                          padding: EdgeInsets.zero,
                          iconSize: size.height * 0.05,
                          onPressed: () {
                            widget.viewContext.value = widget.viewContext.value
                                .copyWith(
                                  scale: widget.viewContext.value.scale * 1.1,
                                );
                          },
                          icon: Icon(
                            Icons.add_box_outlined,
                            color: Color.fromARGB(
                              (widget.bgColor.a * 255).round(),
                              (255 * (1 - widget.bgColor.r)).round(),
                              (255 * (1 - widget.bgColor.g)).round(),
                              (255 * (1 - widget.bgColor.b)).round(),
                            ).withAlpha(150),
                          ),
                        ),
                        // Zoom Out
                        IconButton(
                          padding: EdgeInsets.zero,
                          iconSize: size.height * 0.05,
                          onPressed: () {
                            widget.viewContext.value = widget.viewContext.value
                                .copyWith(
                                  scale: widget.viewContext.value.scale * 0.9,
                                );
                          },
                          icon: Icon(
                            Icons.indeterminate_check_box_outlined,
                            color: Color.fromARGB(
                              (widget.bgColor.a * 255).round(),
                              (255 * (1 - widget.bgColor.r)).round(),
                              (255 * (1 - widget.bgColor.g)).round(),
                              (255 * (1 - widget.bgColor.b)).round(),
                            ).withAlpha(150),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
