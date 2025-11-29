import 'dart:math';
import 'package:flame/components.dart';
import 'package:mygame/source/maps/map1/object/map1_enemy/candy_e1.dart';
import 'package:mygame/source/maps/map1/object/map1_enemy/candy_e2.dart';
import 'package:mygame/source/maps/map1/object/map1_enemy/cookie_e1.dart';
import 'package:mygame/source/maps/map1/object/sugar_cream.dart';
import 'package:mygame/source/maps/map_common_assets.dart';
import 'map1.dart';

class Map1PatternController {
  Map1PatternController(this.game);

  static const MapAssets assets = MapAssets(
    imageAssets: [
      ...CandyE1Enemy.imageAssets,
      ...CandyE2Enemy.imageAssets,
      ...CookieE1Enemy.imageAssets,
      ...SugarCream.imageAssets,
    ],
    audioAssets: [
      ...Map1Enemy.audioAssets,
      ...SugarCream.audioAssets,
    ],
  );

  final Map1Game game;
  final Random _random = Random();

  /// 스폰 타이머
  double _sugarTimer = 0.0;
  double _enemyTimer = 0.0;

  /// Phase 4에서만 0.05s 로 변경됨
  double sugarInterval = 0.2;

  void update(double dt) {
    if (game.isGameOver) return;

    final time = game.elapsedTime.value.inMilliseconds / 1000.0;

    // 항상 SugarCream은 스폰
    _updateSugarCream(dt);

    if (time < 18) {
      _phase1(dt);
    } else if(time < 24) {
      _phase_rest(dt);
    } else if (time < 43) {
      _phase2(dt);
    } else if (time < 59) {
      _phase3(dt);
    } else if (time < 64) {
      _phase4(dt);
    } else {
      _phase5(dt);
    }
  }

  // ----------------------------------------------------------------------
  // 🔥 SugarCream 스폰 로직
  // ----------------------------------------------------------------------
  void _updateSugarCream(double dt) {
    _sugarTimer += dt;

    while (_sugarTimer >= sugarInterval) {
      _sugarTimer -= sugarInterval;

      final x = _random.nextDouble() * game.size.x;
      game.add(
        SugarCream(
          initialPosition: Vector2(x, -200),
          velocity: Vector2(0, 200),
        ));
    }
  }

  // ----------------------------------------------------------------------
  // PHASE 1 (0~20초)
  // SugarCream + Cookie + CandyE1 (0, 80)
  // ----------------------------------------------------------------------
  void _phase1(double dt) {
    _enemyTimer += dt;
    if (_enemyTimer < 0.3) return;
    _enemyTimer = 0;

    double x = _random.nextDouble() * game.size.x;
    var pos = Vector2(x, -200);

    // final type = _random.nextInt(2); // CandyE1 / CookieE1 only

      game.add(CandyE1Enemy(
        initialPosition: pos,
        attackPower: 1,
        velocity: Vector2(0, 160),
      ));
      final s = _random.nextDouble() * 60 + 40;
    x = _random.nextDouble() * game.size.x;
    pos = Vector2(x, -200);
      game.add(CookieE1Enemy(
        initialPosition: pos,
        size: Vector2(s, s),
        attackPower: 3,
        velocity: Vector2(0, 160),
      ));
  }

  // ----------------------------------------------------------------------
  // PHASE 2 (23~43초)
  // SugarCream + Cookie + CandyE1 ((±30), 80)
  // ----------------------------------------------------------------------
  void _phase2(double dt) {
    _enemyTimer += dt;
    if (_enemyTimer < 0.3) return;
    _enemyTimer = 0;

    double x = _random.nextDouble() * game.size.x;
    var pos = Vector2(x, -200);

    final type = _random.nextInt(2);

    // if (type == 0) {
      final dx = _random.nextBool() ? 30.0 : -30.0;
      game.add(CandyE1Enemy(
        initialPosition: pos,
        attackPower: 1,
        velocity: Vector2(dx, 160),
      ));
    // } else {
    final s = _random.nextDouble() * 80 + 40;
    x = _random.nextDouble() * game.size.x;
    pos = Vector2(x, -200);
      game.add(CookieE1Enemy(
        initialPosition: pos,
        size: Vector2(s, s),
        attackPower: 3,
        velocity: Vector2(0, 160),
      ));
    // }
  }

  // ----------------------------------------------------------------------
  // PHASE 3 (46~59초)
  // Phase1 + CandyE2 추가 (0, 160)
  // ----------------------------------------------------------------------
  void _phase3(double dt) {
    _enemyTimer += dt;
    if (_enemyTimer < 0.4) return;
    _enemyTimer = 0;

    double x = _random.nextDouble() * game.size.x;
    var pos = Vector2(x, -200);

    // final type = _random.nextInt(3);

    // if (type == 0) {
      game.add(CandyE1Enemy(
        initialPosition: pos,
        attackPower: 1,
        velocity: Vector2(0, 160),
      ));
    // } else if (type == 1) {
    final s = _random.nextDouble() * 60 + 40;
    x = _random.nextDouble() * game.size.x;
    pos = Vector2(x, -200);
      game.add(CookieE1Enemy(
        initialPosition: pos,
        size: Vector2(s, s),
        attackPower: 3,
        velocity: Vector2(0, 160),
      ));
    // } else {
      game.add(CandyE2Enemy(
        initialPosition: pos,
        attackPower: 5,
        velocity: Vector2(0, 300),
      ));
    // }
  }

  // ----------------------------------------------------------------------
  // PHASE 4 (59~64초) - 보너스 타임
  // SugarCream만 0.05초당 1개씩
  // ----------------------------------------------------------------------
  void _phase4(double dt) {
    sugarInterval = 0.03;

    // Enemy 스폰 없음
  }

  // ----------------------------------------------------------------------
  // PHASE Rest - 휴식 타임
  // ----------------------------------------------------------------------
  void _phase_rest(double dt) {
    // 스폰 없음
    // Enemy 스폰 없음
  }

  // ----------------------------------------------------------------------
  // PHASE 5 (64초~)
  // Phase3 + 모든 Enemy에 x축 Velocity 추가
  // ----------------------------------------------------------------------
  void _phase5(double dt) {
    sugarInterval = 0.2;

    _enemyTimer += dt;
    if (_enemyTimer < 0.4) return;
    _enemyTimer = 0;

    double x = _random.nextDouble() * game.size.x;
    var pos = Vector2(x, -200);

    // final type = _random.nextInt(3);
    final extraX = [ -60, -20, 20, 60 ][_random.nextInt(4)];

    // if (type == 0) {
      game.add(CandyE1Enemy(
        initialPosition: pos,
        attackPower: 1,
        velocity: Vector2(extraX.toDouble(), 160),
      ));
    // } else if (type == 1) {
      final s = _random.nextDouble() * 60 + 40;
    x = _random.nextDouble() * game.size.x;
    pos = Vector2(x, -200);
      game.add(CookieE1Enemy(
        initialPosition: pos,
        size: Vector2(s, s),
        attackPower: 3,
        velocity: Vector2(extraX.toDouble(), 160),
      ));
    // } else {
    x = _random.nextDouble() * game.size.x;
    pos = Vector2(x, -200);
      game.add(CandyE2Enemy(
        initialPosition: pos,
        attackPower: 2,
        velocity: Vector2(extraX.toDouble(), 300),
      ));
    // }
  }
}
