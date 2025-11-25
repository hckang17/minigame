// lib/game/core/player.dart
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/events.dart';
import 'package:flutter/services.dart';

class Player extends RectangleComponent
    with KeyboardHandler, CollisionCallbacks {
  Player({
    this.maxHp = 3,
    Vector2? size,
    Anchor anchor = Anchor.center,
  }) : super(
          size: size ?? Vector2(20, 20),
          anchor: anchor,
        ) {
    currentHp = maxHp;
  }

  /// 최대 체력
  final int maxHp;

  /// 현재 체력
  late int currentHp;

  /// 이동 속도 (px/sec)
  double moveSpeed = 260;

  // ── PC용 키 입력 상태 ──
  bool _moveLeft = false;
  bool _moveRight = false;
  bool _moveUp = false;
  bool _moveDown = false;

  // 🔥 조이스틱/패드에서 넣어주는 입력 방향 (-1.0 ~ 1.0)
  Vector2 _padDirection = Vector2.zero();

  /// 외부(맵)에서 호출해줄 메서드
  void setPadDirection(Vector2 dir) {
    _padDirection = dir;
  }


  @override
  Future<void> onLoad() async {
    await super.onLoad();
    paint = Paint()..color = const Color(0xFF00FFAA); // 기본 색
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);

    // 1) 입력 방향 합성 (키보드 + 조이스틱)
    final dir = Vector2.zero();

    // ───────────────────────────
    // 키보드 이동 (PC)
    // ───────────────────────────
    if (_moveLeft) {
      position.x -= moveSpeed * dt;
    }
    if (_moveRight) {
      position.x += moveSpeed * dt;
    }
    if (_moveUp) {
      position.y -= moveSpeed * dt;
    }
    if (_moveDown) {
      position.y += moveSpeed * dt;
    }

    // 조이스틱 방향도 합쳐주기
    dir.x += _padDirection.x;
    dir.y += _padDirection.y;

    if (dir.length2 > 0) {
      dir.normalize();
      position += dir * moveSpeed * dt;
    }

    // 화면 경계 제한은 맵에서 override하여 적용하게 남겨둔다.
  }

  // ─────────────────────────────────────────
  // PC 키보드 입력 처리
  // ─────────────────────────────────────────
  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    _moveLeft = keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA);

    _moveRight = keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD);

    _moveUp = keysPressed.contains(LogicalKeyboardKey.arrowUp) ||
        keysPressed.contains(LogicalKeyboardKey.keyW);

    _moveDown = keysPressed.contains(LogicalKeyboardKey.arrowDown) ||
        keysPressed.contains(LogicalKeyboardKey.keyS);

    return true;
  }

  // ─────────────────────────────────────────
  // HP / 데미지 처리
  // ─────────────────────────────────────────
  void onHit(int damage) {
    currentHp -= damage;
    print('[Player] 남은 HP : $currentHp');
    if (currentHp <= 0) {
      currentHp = 0;
      print('[Player] onDeath호출!!');
      onDeath();
    }
  }

  void onDeath() {
    // 기본 Player는 죽어도 아무것도 하지 않음
    // Map1Player, Map2Player 등에서 override해서 사용한다.
  }
}