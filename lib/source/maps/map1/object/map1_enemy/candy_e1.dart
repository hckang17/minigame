import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:mygame/source/enemy.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/maps/map1/map1.dart';
import 'package:mygame/source/maps/map1/map1_assets_const.dart';
import 'package:mygame/source/maps/map_common_assets.dart';

/// 🍬 Candy Enemy 01
/// - 스킨: enemy_skin/candy/candy_e1.png
/// - 히트박스: 원형
class CandyE1Enemy extends Map1Enemy {
  static const List<String> imageAssets = [
    Map1Assets.candyE1Skin,
  ];

  static const List<String> audioAssets = [
    // 개별 고유 효과음이 있다면 여기에, 없으면 빈 리스트
  ];

  static const MapAssets assets = MapAssets(
    imageAssets: imageAssets,
    audioAssets: audioAssets,
  );

  CandyE1Enemy({
    required Vector2 initialPosition,
    int attackPower = 1,
    Vector2? size,
    Vector2? velocity,
  }) : super(
          initialPosition: initialPosition,
          attackPower: attackPower,
          spritePath: Map1Assets.candyE1Skin,
          hitboxShape: InteractableHitboxShape.circle,
          size: size ?? Vector2.all(32),      // PNG를 32×32로 쓰고 싶다 가정
          velocity: velocity ?? Vector2(0, 150), // 기본: 아래로 내려오기
        );

  // 1초에 1바퀴(2π rad/s) 도는 속도
  static const double _spinSpeed = 2 * math.pi;

  @override
  void update(double dt) {
    super.update(dt);
    angle += _spinSpeed * dt; // 👈 빙글빙글
  }
}