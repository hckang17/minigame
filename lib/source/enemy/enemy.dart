// lib/game/core/enemy.dart
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:mygame/source/player/player.dart';

class Enemy extends RectangleComponent with CollisionCallbacks {
  Enemy({
    this.attackPower = 1,
    this.speedY = 150,
    this.speedX = 0,
    Vector2? position,
    Vector2? size,
    Anchor anchor = Anchor.center,
  }) : super(
          position: position ?? Vector2.zero(),
          size: size ?? Vector2(30, 30),
          anchor: anchor,
        );

  /// 플레이어와 충돌했을 때 줄 데미지
  int attackPower;

  /// 기본 세로(아래) 이동 속도 (px/sec)
  double speedY;
  double speedX;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    paint = Paint()..color = const Color(0xFFFF5555); // 기본 색
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);

    // 기본 구현: 아래로 직선 이동
    position.y += speedY * dt;

    // 화면 밖 제거 등은 기본 enemy에서는 하지 않고,
    // 각 map에서 Enemy를 상속한 클래스에서 처리해도 된다.
  }

  /// Player와 충돌했을 때 기본 동작
  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    // if (other is Player) {
    //   other.onHit(attackPower);
    //   print('[enemy] 충돌!');
    //   print('[enemy] Player의 남은 HP : ${other.currentHp}');
    //   // 기본 구현에서는 여기까지만 하고,
    //   // 각 맵에서 Enemy를 상속해서 추가 행동(자폭, 이펙트 등)을 정의할 수 있다.
    // }
  }
}
