import 'package:flame/components.dart';
import 'package:mygame/source/enemy/enemy.dart';
import 'package:mygame/source/maps/map1/map1.dart';


/// 🍪 Cookie Enemy 01
/// - 스킨: enemy_skin/cookie/cookie_e1.png
/// - 히트박스: 사각형
class CookieE1Enemy extends Map1Enemy {
  CookieE1Enemy({
    required Vector2 initialPosition,
    int attackPower = 3,
    Vector2? size,
  }) : super(
          initialPosition: initialPosition,
          attackPower: attackPower,
          spritePath: 'enemy_skin/cookie/cookie_e1.png',
          hitboxShape: EnemyHitboxShape.rectangle,
          size: size ?? Vector2(32, 32),    // 가로가 살짝 긴 쿠키 느낌
          velocity: Vector2(0, 130),
        );

}