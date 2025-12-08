import 'package:flutter/material.dart';

/// Canvas 뷰의 상태를 관리하는 데이터 모델
class ViewContext {
  /// Canvas 중심점 좌표
  final Offset canvasCenter;
  
  /// 확대/축소 배율 (1.0 = 기본)
  final double scale;

  ViewContext({required this.canvasCenter, required this.scale});

  ViewContext copyWith({Offset? canvasCenter, double? scale}) {
    return ViewContext(
      canvasCenter: canvasCenter ?? this.canvasCenter,
      scale: scale ?? this.scale,
    );
  }
}