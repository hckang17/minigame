// lib/source/player_hitbox.dart
import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:mygame/source/interactable_object.dart';

import 'package:mygame/source/player.dart';
import 'package:mygame/source/enemy.dart';
// Plus 아이템 베이스가 있으면 여기 import
// import 'package:mygame/source/interactable_object.dart';

/// 🔴 Enemy 데미지 판정용 "코어" 히트박스 (작은 원)
class PlayerCoreHitbox extends CircleHitbox {
  PlayerCoreHitbox({
    required double radius,
  }) : super(
          radius: radius,
          collisionType: CollisionType.active,
        ) {
    anchor = Anchor.center;
    position = Vector2.zero();

    paint = Paint()..color = const Color(0x55FF0000);
    renderShape = false;
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    ShapeHitbox other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    // 1) 이 Hitbox의 부모는 Player여야 함
    final parentComponent = parent;
    if (parentComponent is! Player) return;
    final player = parentComponent as Player;

    // 2) 상대 Hitbox의 부모가 Enemy인지 확인
    final otherParent = other.parent;
    if (otherParent is Enemy) {
      // ❌ 여기서 바로 player.onDamageHit(...) 하지 말고
      // ✅ Enemy 쪽 콜백으로 넘긴다
      otherParent.onHitPlayerCore(
        player: player,
        intersectionPoints: intersectionPoints,
        playerHitbox: this,
      );
    }
  }
}

/// 🟦 SugarCream 등 Plus 요소 판정용 "몸 전체" 히트박스
class PlayerBodyHitbox extends RectangleHitbox {
  PlayerBodyHitbox({
    required Vector2 size,
  }) : super(
          size: size,
          collisionType: CollisionType.active,
        ) {
    anchor = Anchor.center;
    position = Vector2.zero();

    paint = Paint()..color = const Color(0x5500FFFF);
    renderShape = false;
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    ShapeHitbox other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    final parentComponent = parent;
    if (parentComponent is! Player) return;
    final player = parentComponent as Player;

    final otherParent = other.parent;

    // 🧁 예: Enemy가 아니라 Plus 아이템(InteractableObject) 계열이라면
    if (otherParent is InteractableObject) {
      // 나중에 Plus 전용 베이스 만들고 콜백 뽑고 싶으면
      // 인터페이스/추상메서드로 정리 가능
      // ex) (otherParent as PlusPickupObject).onPickup(player);
    }

    // Enemy에 바디맞았을 때 특별한 처리를 하고 싶다면:
    if (otherParent is Enemy) {
      otherParent.onHitPlayerBody(
        player: player,
        intersectionPoints: intersectionPoints,
        playerHitbox: this,
      );
    }
  }
}