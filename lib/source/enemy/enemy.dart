import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/flame.dart';
import 'package:mygame/source/player/player.dart';

enum EnemyHitboxShape {
  circle,
  rectangle,
}

/// 공통 Enemy 베이스
/// - spritePath 기반으로 스프라이트 자동 로드
/// - animation 또는 spritePath 둘 중 하나만 쓰면 됨
/// - 기본 도형 Enemy도 가능
class Enemy extends PositionComponent with CollisionCallbacks {
  Enemy({
    this.attackPower = 1,
    Vector2? position,
    Vector2? size,
    Anchor anchor = Anchor.center,   // 👈 Enemy는 center 기준
    Vector2? velocity,
    this.animation,
    this.spritePath,
    this.hitboxShape = EnemyHitboxShape.circle,
  })  : velocity = velocity ?? Vector2(0, 150),
        super(
          position: position ?? Vector2.zero(),
          size: size ?? Vector2(30, 30),
          anchor: anchor,
        );

  int attackPower;
  Vector2 velocity;

  /// 스프라이트/애니메이션
  final SpriteAnimation? animation;
  final String? spritePath;

  final EnemyHitboxShape hitboxShape;

  PositionComponent? _visualBody;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // 1) 애니메이션 스킨
    if (animation != null) {
      final animComp = SpriteAnimationComponent(
        animation: animation!,
        size: size,
      )
        ..anchor = Anchor.center
        ..position = Vector2.zero();     // 👈 Enemy 중심에 배치

      _visualBody = animComp;
      add(animComp);

      _addHitboxByShape();
      return;
    }

    // 2) spritePath → 이미지 로드
    if (spritePath != null) {
      final image = await Flame.images.load(spritePath!);
      final sprite = Sprite(image);

      final spriteComp = SpriteComponent(
        sprite: sprite,
        size: size,
      )
        ..anchor = Anchor.center
        ..position = Vector2.zero();     // 👈 Enemy 중심에 배치

      _visualBody = spriteComp;
      add(spriteComp);

      _addHitboxByShape();
      return;
    }

    // 3) 스킨 없는 기본 Enemy (원형)
    final radius = size.x / 2;
    final circle = CircleComponent(
      radius: radius,
      paint: Paint()..color = const Color(0xFFFF5555),
    )
      ..anchor = Anchor.center
      ..position = Vector2.zero();       // 👈 Enemy 중심에 배치

    _visualBody = circle;
    add(circle);

    final hitbox = CircleHitbox(radius: radius)
      ..anchor = Anchor.center
      ..position = Vector2.zero();
      // ..renderShape = true;              // 디버깅용(원치 않으면 지워도 됨)
    add(hitbox);
  }

  void _addHitboxByShape() {
    ShapeHitbox hitbox;

    switch (hitboxShape) {
      case EnemyHitboxShape.circle:
        hitbox = CircleHitbox(radius: size.x / 2);
        break;

      case EnemyHitboxShape.rectangle:
        hitbox = RectangleHitbox();
        break;
    }

    hitbox
      ..anchor = Anchor.center
      ..position = Vector2.zero();   // 👈 Enemy 중심과 딱 겹치게
      // ..renderShape = true;         // 디버그용 (나중에 끄고 싶으면 false 또는 삭제)

    add(hitbox);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    // Enemy 베이스에서는 데미지 처리 안 하고,
    // 맵 전용 Enemy(Map1Enemy 등)에서 처리하는 구조로 가도 됨
    // if (other is Player) {
    //   other.onHit(attackPower);
    // }
  }
}
