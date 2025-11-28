import 'dart:ui';

import 'package:flame/components.dart';
import 'package:mygame/source/interactable_object.dart';

/// 공통 Enemy 베이스
/// - InteractableObject를 상속받아 시각/충돌/이동 처리 상속
class Enemy extends InteractableObject {
  Enemy({
    this.attackPower = 1,
    Vector2? position,
    Vector2? size,
    Anchor anchor = Anchor.center,
    Vector2? velocity,
    SpriteAnimation? animation,
    String? spritePath,
    InteractableHitboxShape hitboxShape = InteractableHitboxShape.circle,
  }) : super(
          position: position,
          size: size,
          anchor: anchor,
          velocity: velocity ?? Vector2(0, 150), // 👈 Enemy 기본 낙하 속도
          animation: animation,
          spritePath: spritePath,
          hitboxShape: hitboxShape,
        );

  int attackPower;

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    // 여기서 Player 데미지 처리 등 Enemy 전용 로직을 넣거나,
    // Map1Enemy에서 더 구체적으로 오버라이드 해도 됨.
    // if (other is Player) {
    //   other.onHit(attackPower);
    // }
  }
}