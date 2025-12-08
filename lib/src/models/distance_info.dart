/// 각 섹션의 거리 정보와 감지 상태
class DistanceInfo {
  /// 감지된 거리 (m 단위)
  final double distance;

  /// A 타입 감지 여부
  final bool isDetectA;

  /// B 타입 감지 여부
  final bool isDetectB;

  DistanceInfo({
    required this.distance,
    required this.isDetectA,
    required this.isDetectB,
  });
}
