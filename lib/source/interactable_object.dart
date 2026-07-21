import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/flame.dart';

enum InteractableHitboxShape {
  circle,
  rectangle,
}

/// 플레이어와 상호작용하는 공통 오브젝트 베이스
/// - 애니메이션 or 스프라이트 or 기본 도형
/// - Hitbox 자동 생성
/// - velocity 기반 이동
abstract class InteractableObject extends PositionComponent
    with CollisionCallbacks {
  InteractableObject({
    Vector2? position,
    Vector2? size,
    Anchor anchor = Anchor.center, // 기본 center 기준
    Vector2? velocity,
    this.animation,
    this.spritePath,
    this.hitboxShape = InteractableHitboxShape.circle,
  })  : velocity = velocity ?? Vector2.zero(),
        super(
          position: position ?? Vector2.zero(),
          size: size ?? Vector2(30, 30),
          anchor: anchor,
        );

  /// 이동 속도 (dt마다 position += velocity * dt)
  Vector2 velocity;

  /// 스프라이트/애니메이션
  final SpriteAnimation? animation;
  final String? spritePath;

  /// 히트박스 모양
  final InteractableHitboxShape hitboxShape;

  /// 실제로 화면에 보이는 컴포넌트 (Sprite / Animation / Circle 등)
  PositionComponent? visualBody;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // 부모의 중앙 좌표 (로컬 기준)
    final center = Vector2(size.x / 2, size.y / 2);

    // 1) 애니메이션 스킨
    if (animation != null) {
      final animComp = SpriteAnimationComponent(
        animation: animation!,
        size: size,
      )
        ..anchor = Anchor.center
        ..position = center;

      visualBody = animComp;
      add(animComp);

      _addHitboxByShape(); // ✅ center 넘기지 않음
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
        ..position = center;

      visualBody = spriteComp;
      add(spriteComp);

      _addHitboxByShape();
      return;
    }

    // 3) 스킨 없는 기본 오브젝트 (원형)
    final radius = size.x / 2;
    final circle = CircleComponent(
      radius: radius,
      paint: Paint()..color = const Color(0xFFFFFFFF),
    )
      ..anchor = Anchor.center
      ..position = center;

    visualBody = circle;
    add(circle);

    final hitbox = CircleHitbox(radius: radius);
    hitbox.renderShape = debugMode;
    // hitbox.renderShape = true; // 필요하면 켜서 디버그

    add(hitbox);
  }

  void _addHitboxByShape() {
    ShapeHitbox hitbox;

    switch (hitboxShape) {
      case InteractableHitboxShape.circle:
        hitbox = CircleHitbox(radius: size.x / 2);
        break;

      case InteractableHitboxShape.rectangle:
        hitbox = RectangleHitbox();
        break;
    }

    // ❌ anchor/position 건드리지 말 것
    // hitbox.anchor = Anchor.center;
    // hitbox.position = ...;

    hitbox.renderShape = debugMode;
    add(hitbox);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
  }
}
