/// 스킨 설정
library;

import 'package:mygame/model/ability/ability_stats.dart';

class PlayerSkin {
  final String id; // "default", "red_knight" 같은 고유 ID
  final String name; // UI 표기용
  final String spritePath; // 스프라이트 이미지 경로

  final AbilityStats statBonuses;

  // 🔥 애니메이션 설정용 (옵션)
  final int? frameWidth;
  final int? frameHeight;
  final int? frameCount;
  final double? stepTime; // 초 단위, 한 프레임 유지 시간

  const PlayerSkin({
    required this.id,
    required this.name,
    required this.spritePath,
    this.statBonuses = AbilityStats.zero,
    this.frameWidth,
    this.frameHeight,
    this.frameCount,
    this.stepTime,
  });

  factory PlayerSkin.fromJson(Map<String, dynamic> json) {
    return PlayerSkin(
      id: json['id'] as String,
      name: json['name'] as String,
      spritePath: json['spritePath'] as String,
      statBonuses: AbilityStats.fromJson(
        (json['statBonuses'] as Map?)?.cast<String, dynamic>(),
      ),
      frameWidth: (json['frameWidth'] as num?)?.toInt(),
      frameHeight: (json['frameHeight'] as num?)?.toInt(),
      frameCount: (json['frameCount'] as num?)?.toInt(),
      stepTime: (json['stepTime'] as num?)?.toDouble(),
    );
  }

  bool get isAnimated =>
      frameWidth != null &&
      frameHeight != null &&
      frameCount != null &&
      (frameCount ?? 0) > 1;

  @override
  String toString() {
    return 'PlayerSkin(id: $id, name: $name)';
  }
}
