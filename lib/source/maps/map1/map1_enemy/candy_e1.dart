import 'package:flame/components.dart';
import 'package:mygame/source/enemy/enemy.dart';
import 'package:mygame/source/maps/map1/map1.dart';

/// 🍬 Candy Enemy 01
/// - 스킨: enemy_skin/candy/candy_e1.png
/// - 히트박스: 원형
class CandyE1Enemy extends Map1Enemy {
  CandyE1Enemy({
    required Vector2 initialPosition,
    int attackPower = 1,
    Vector2? size,
  }) : super(
          initialPosition: initialPosition,
          attackPower: attackPower,
          spritePath: 'enemy_skin/candy/candy_e1.png',
          hitboxShape: EnemyHitboxShape.circle,
          size: size ?? Vector2.all(32),      // PNG를 32×32로 쓰고 싶다 가정
          velocity: Vector2(0, 150), // 기본: 아래로 내려오기
        );
}