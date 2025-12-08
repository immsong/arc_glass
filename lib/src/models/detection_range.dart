/// 감지 대상 거리 범위
class DetectionRange {
  /// 감지 시작 거리 (m)
  final double startDistance;

  /// 감지 종료 거리 (m)
  final double endDistance;

  DetectionRange({required this.startDistance, required this.endDistance});
}
