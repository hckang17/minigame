import 'dart:math';

import 'package:flame/components.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/maps/map3/map3.dart';
import 'package:mygame/source/maps/map3/map3_assets_const.dart';
import 'package:mygame/source/maps/map_common_assets.dart';

class Map3PatternController {
  Map3PatternController(this.game);

  static const MapAssets assets = MapAssets(
    imageAssets: [
      Map3Assets.candyE1Skin,
      Map3Assets.candyE2Skin,
      Map3Assets.cookieE1Skin,
      Map3Assets.sugarCreamSkin,
    ],
    audioAssets: [Map3Assets.crashSfx, Map3Assets.itemGetSfx],
  );

  final Map3Game game;
  final Random _random = Random();
  double _enemyTimer = 0;
  double _pickupTimer = 0;
  double _burstTimer = 0;
  bool _spawnLeft = true;

  void update(double dt) {
    _pickupTimer += dt;
    if (_pickupTimer >= 0.35) {
      _pickupTimer -= 0.35;
      game.add(
        Map3SugarCream(
          initialPosition: Vector2(_random.nextDouble() * game.size.x, -60),
          velocity: Vector2(0, 240),
        ),
      );
    }

    final seconds = game.elapsedTime.value.inMilliseconds / 1000;
    if (seconds < 12) {
      _lanePattern(dt);
    } else if (seconds < 30) {
      _aimedPattern(dt);
    } else {
      _fanPattern(dt);
    }
  }

  void _lanePattern(double dt) {
    _enemyTimer += dt;
    if (_enemyTimer < 0.45) return;
    _enemyTimer = 0;

    final x = game.size.x * (_spawnLeft ? 0.25 : 0.75);
    _spawnLeft = !_spawnLeft;
    game.add(
      Map3Enemy(
        initialPosition: Vector2(x, -50),
        spritePath: Map3Assets.candyE1Skin,
        velocity: Vector2(_spawnLeft ? 70 : -70, 260),
        spinSpeed: 5,
        size: Vector2.all(34),
      ),
    );
  }

  void _aimedPattern(double dt) {
    _enemyTimer += dt;
    if (_enemyTimer < 0.32) return;
    _enemyTimer = 0;

    final spawn = Vector2(_random.nextDouble() * game.size.x, -60);
    final direction = game.player.position - spawn;
    if (!direction.isZero()) direction.normalize();
    game.add(
      Map3Enemy(
        initialPosition: spawn,
        spritePath: Map3Assets.cookieE1Skin,
        hitboxShape: InteractableHitboxShape.rectangle,
        velocity: direction * 310,
        attackPower: 3,
        size: Vector2.all(52),
        spinSpeed: 1.8,
      ),
    );
  }

  void _fanPattern(double dt) {
    _burstTimer += dt;
    if (_burstTimer < 1.4) return;
    _burstTimer = 0;

    final origin = Vector2(game.size.x / 2, -50);
    for (var index = 0; index < 9; index++) {
      final dx = -200 + index * 50.0;
      game.add(
        Map3Enemy(
          initialPosition: origin.clone(),
          spritePath:
              index.isEven ? Map3Assets.candyE2Skin : Map3Assets.candyE1Skin,
          velocity: Vector2(dx, 300),
          attackPower: index.isEven ? 3 : 2,
          size: Vector2.all(32),
          spinSpeed: index.isEven ? 7 : -7,
        ),
      );
    }
  }
}
