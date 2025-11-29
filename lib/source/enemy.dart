import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/player.dart';

/// 공통 Enemy 베이스
class Enemy extends InteractableObject {
  Enemy({
    this.attackPower = 1,
    Vector2? position,
    Vector2? size,
    Anchor anchor = Anchor.center,
    Vector2? velocity,
    SpriteAnimation? animation,
    String? spritePath,
    InteractableHitboxShape hitboxShape =
        InteractableHitboxShape.circle,
  }) : super(
          position: position,
          size: size,
          anchor: anchor,
          velocity: velocity ?? Vector2(0, 150),
          animation: animation,
          spritePath: spritePath,
          hitboxShape: hitboxShape,
        );

  int attackPower;

  /// 🔥 Player Core Hitbox와 부딪혔을 때 호출되는 콜백
  /// (기본은 아무것도 안 함 → 각 맵 Enemy에서 override)
  void onHitPlayerCore({
    required Player player,
    required Set<Vector2> intersectionPoints,
    required ShapeHitbox playerHitbox,
  }) {
    // 기본 구현: 아무것도 안함
  }

  /// 🔥 Player Body Hitbox와 부딪혔을 때 콜백 (필요하면 사용)
  void onHitPlayerBody({
    required Player player,
    required Set<Vector2> intersectionPoints,
    required ShapeHitbox playerHitbox,
  }) {
    // 기본 구현: 아무것도 안함
  }

  /// 현재로서는 불필요한 오버라이드
  // @override
  // void onCollisionStart(
  //     Set<Vector2> intersectionPoints, PositionComponent other) {
  //   super.onCollisionStart(intersectionPoints, other);
  //   // 여기서는 더 이상 PlayerCoreHitbox 같은 걸 체크할 수 없음
  //   // (other는 Player 같은 부모 컴포넌트라서)
  // }
}