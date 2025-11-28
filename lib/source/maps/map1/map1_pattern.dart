import 'dart:math';
import 'package:flame/components.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/maps/map1/object/map1_enemy/candy_e1.dart';
import 'package:mygame/source/maps/map1/object/map1_enemy/candy_e2.dart';
import 'package:mygame/source/maps/map1/object/map1_enemy/cookie_e1.dart';
import 'package:mygame/source/maps/map1/object/sugar_cream.dart';
import 'package:mygame/source/maps/map_common_assets.dart';
import 'map1.dart';

class Map1PatternController {
  Map1PatternController(this.game);

  // 🔹 이 컨트롤러가 사용하는 모든 Enemy / Item 관련 assets
  static const MapAssets assets = MapAssets(
    imageAssets: [
      ...CandyE1Enemy.imageAssets,
      ...CandyE2Enemy.imageAssets,
      ...CookieE1Enemy.imageAssets,
      ...SugarCream.imageAssets,
    ],
    audioAssets: [
      ...Map1Enemy.audioAssets,   // Enemy 공통 효과음
      ...SugarCream.audioAssets,  // SugarCream의 효과음
    ],
  );

  final Map1Game game;
  final Random _random = Random();

  // 타이머 기반 단발 이벤트 컨트롤용 플래그
  bool waveSpawned = false;

  // 🔹 SugarCream 스폰용 타이머 (1초당 5개 → 0.2초에 한 번)
  double _sugarCreamTimer = 0.0;

  /// 매 프레임 업데이트 → 시간 기반으로 패턴 실행
  void update(double dt) {
    if (game.isGameOver) return;

    final elapsed = game.elapsedTime.value; // 👈 Duration
    final seconds = elapsed.inMilliseconds / 1000.0;

    // ✅ 아이템(SugarCream)은 게임 내내 계속 스폰
    _updateSugarCream(dt);

    // 0 ~ 10초: 기본 랜덤 스폰
    if (seconds < 10) {
      _basicRandomSpawn(dt);
    }
    // 10초 ~ 20초: 웨이브 1회 출현
    else if (seconds < 20) {
      if (!waveSpawned) {
        _spawnWave();
        waveSpawned = true;
      }
    }
    // 20초 이후: 하드 패턴
    else {
      _hardPattern(dt);
    }
  }

  // -------------------------------
  // SugarCream 스폰 로직 (게임 중 상시)
  // -------------------------------
  void _updateSugarCream(double dt) {
    _sugarCreamTimer += dt;

    // 1초에 5개 → 0.2초당 1개
    const interval = 0.2;

    while (_sugarCreamTimer >= interval) {
      _sugarCreamTimer -= interval;

      final x = _random.nextDouble() * game.size.x;
      _spawnSugarCream(Vector2(x, -60));  // 화면 위에서 살짝 위에서 떨어지도록
    }
  }

  void _spawnSugarCream(Vector2 pos) {
    game.add(
      SugarCream(
        initialPosition: pos,
        scorePlus: 1,
      ),
    );
  }

  // -------------------------------
  // 기본 랜덤 스폰 (0 ~ 10초)
  // -------------------------------
  double _basicTimer = 0;
  void _basicRandomSpawn(double dt) {
    _basicTimer += dt;
    if (_basicTimer >= 0.2) {
      _basicTimer = 0;
      final x = _random.nextDouble() * game.size.x;
      _spawnEnemy(Vector2(x, -200));
    }
  }

  // -------------------------------
  // 웨이브 스폰 (10초)
  // -------------------------------
  void _spawnWave() {
    const count = 6;
    final gap = game.size.x / (count + 1);

    for (int i = 1; i <= count; i++) {
      final x = gap * i;
      _spawnEnemy(Vector2(x, -40));
    }
  }

  // -------------------------------
  // 하드 패턴 (20초 이후)
  // -------------------------------
  double _hardTimer = 0;
  bool left = true;

  void _hardPattern(double dt) {
    _hardTimer += dt;
    if (_hardTimer >= 0.6) {
      _hardTimer = 0;

      final x = left ? game.size.x * 0.2 : game.size.x * 0.8;
      left = !left;

      _spawnEnemy(Vector2(x, -30));
    }
  }

  // -------------------------------
  // Enemy 추가
  // -------------------------------
  void _spawnEnemy(Vector2 pos) {
    // 0: CandyE1, 1: CandyE2, 2: CookieE1
    final type = _random.nextInt(3);
    late double eS;

    switch (type) {
      case 0:
        game.add(CandyE1Enemy(initialPosition: pos, attackPower: 1));
        break;
      case 1:
        game.add(CandyE2Enemy(initialPosition: pos, attackPower: 2));
        break;
      case 2:
      default:
        eS = _random.nextDouble() * 120 + 80; // emphasizedSize
        game.add(
          CookieE1Enemy(
            initialPosition: pos,
            attackPower: 3,
            size: Vector2(eS, eS),
          ),
        );
        break;
    }
  }
}
