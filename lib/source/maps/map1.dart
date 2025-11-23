// lib/game/maps/map1.dart
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/text.dart';  // Flame의 TextStyle
import 'package:flame/camera.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/events.dart';
import '../player/player.dart';
import '../enemy/enemy.dart';
import 'package:flame_audio/flame_audio.dart';

class Map1Game extends FlameGame
    with HasCollisionDetection, HasKeyboardHandlerComponents {
  Map1Game({required this.initialVolume});

  final double initialVolume;
  late double volume;

  late Map1Player player;
  late Timer _enemySpawnTimer;
  final Random _random = Random();

  bool isGameOver = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    volume = initialVolume;

    FlameAudio.bgm.initialize();
    await FlameAudio.bgm.play('bgm/bgm_1.mp3', volume: volume);

    // 세로 화면 고정 (원하는 값으로 조정)
    // camera.viewport = FixedResolutionViewport(
    //   resolution: Vector2(360, 640),
    // );


    // 플레이어 생성 (Map1 전용 Player)
    player = Map1Player(maxHp: 3)..position = Vector2(size.x / 2, size.y - 80);
    add(player);

    // 적 스폰 타이머
    _enemySpawnTimer = Timer(
      0.8,
      onTick: _spawnEnemy,
      repeat: true,
    );
  }

  void _spawnEnemy() {
    if (isGameOver) return;

    final x = _random.nextDouble() * size.x;
    final enemy = Map1Enemy(
      initialPosition: Vector2(x, -30),
    );
    add(enemy);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _enemySpawnTimer.update(dt);
  }

  /// 설정에서 볼륨이 바뀌었을 때 게임 쪽으로 전달하고 싶으면 사용
  void updateVolume(double v) {
    volume = v;
  }

  /// 플레이어가 죽었을 때 호출
  void onPlayerDead() {
    if (isGameOver) return;
    isGameOver = true;

    // TODO: 게임오버 연출 (텍스트, 버튼 등) 추가
    print('게임오버');
  }
}

// ─────────────────────────────────────────
// Map1 전용 플레이어: 화면 클램프 + onDeath 처리 override
// ─────────────────────────────────────────
class Map1Player extends Player with HasGameRef<Map1Game> {
  Map1Player({super.maxHp});

  @override
  void update(double dt) {
    super.update(dt);

    // 화면 경계 안에만 있도록 X 좌표 클램프
    final halfWidth = size.x / 2;
    final halfHeight = size.y / 2;
    final maxX = gameRef.size.x - halfWidth;
    final minX = halfWidth;
    final maxY = gameRef.size.y - halfHeight;
    final minY = halfHeight;

    if (position.x < minX) position.x = minX;
    if (position.x > maxX) position.x = maxX;
    if (position.y < minY) position.y = minY;
    if (position.y > maxY) position.y = maxY;
  }

  @override
  void onDeath() {
    super.onDeath();
    gameRef.onPlayerDead();
  }
}

// ─────────────────────────────────────────
// Map1 전용 Enemy: 아래로 떨어지다가 화면 밖이면 제거
// 패턴이 필요하면 여기서 override해서 구현
// ─────────────────────────────────────────
class Map1Enemy extends Enemy with HasGameRef<Map1Game> {
  Map1Enemy({required Vector2 initialPosition})
      : super(
          position: initialPosition,
          speedY: 170,
          speedX: 0,
          attackPower: 1,
        );
  
  late AudioPool crash_effect;
  
  @override
  Future<void> onLoad() async{
  // Map1Enemy가 로딩될 때
  super.onLoad();
  crash_effect = await FlameAudio.createPool(
    'effects/crash-3.mp3',
    maxPlayers: 3
  );
  }

  @override
  void update(double dt) {
    super.update(dt);

    // 화면 아래로 완전히 나가면 제거
    if (position.y - size.y / 2 > gameRef.size.y + 40) {
      removeFromParent();
    }

    // 여기에 탄막 패턴, 좌우 흔들림, 속도 변화 등 추가 가능:
    // position.x += sin(gameRef.currentTime * 2) * 50 * dt; 같은 느낌으로
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    // Player와 충돌했을 때만 처리
    if (other is Map1Player) {
      // 1) 플레이어에게 데미지 주기 (Enemy 기본 로직 활용)
      other.onHit(attackPower);

      // 2) 효과음 재생
      crash_effect.start();

      // 3) 충돌 위치에 데미지 텍스트 추가
      // intersectionPoints가 비어있을 수도 있으니 fallback으로 플레이어 위치 사용
      final hitPosition = intersectionPoints.isNotEmpty
          ? intersectionPoints.first
          : other.position.clone();

      gameRef.add(
        DamageText(position: hitPosition),
      );
    }

    // 4) 적은 충돌 후 제거
    removeFromParent();
  }
}

// 맨 아래에 추가
class DamageText extends TextComponent {
  double _life = 0.8; // 몇 초 동안 보일지

  DamageText({
    required Vector2 position,
    String text = 'HP - 1',
  }) : super(
          text: text,
          position: position,
          anchor: Anchor.center,
          textRenderer: TextPaint(
            style: TextStyle(     // ← 여기!
              fontSize: 18,
              color: ui.Color.fromARGB(128, 255, 0, 0),
            ),
          ),
        );

  @override
  void update(double dt) {
    super.update(dt);

    _life -= dt;
    // 살짝 위로 올라가는 연출
    position.y -= 30 * dt;

    if (_life <= 0) {
      removeFromParent();
    }
  }
}
