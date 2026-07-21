import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:mygame/presenter/widget/game_text_effect.dart';
import 'package:mygame/source/collectible.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/maps/scrolling_stage_game.dart';
import 'package:mygame/source/player.dart';

class ScorePickup<G extends ScrollingStageGame> extends InteractableObject
    with HasGameRef<G>, Collectible {
  ScorePickup({
    required Vector2 initialPosition,
    required String super.spritePath,
    this.scorePlus = 1,
    Vector2? size,
    Vector2? velocity,
    super.hitboxShape = InteractableHitboxShape.rectangle,
  }) : super(
          position: initialPosition,
          size: size ?? Vector2(24, 32),
          velocity: velocity ?? Vector2(0, 160),
        );

  final int scorePlus;
  static const double _maxAngle = math.pi / 6;
  static const double _wobblePeriod = 1.2;

  @override
  void update(double dt) {
    super.update(dt);
    final seconds = gameRef.elapsedTime.value.inMilliseconds / 1000;
    const omega = 2 * math.pi / _wobblePeriod;
    angle = math.sin(seconds * omega) * _maxAngle;

    if (gameRef.isOutsideStage(this)) {
      removeFromParent();
    }
  }

  @override
  void onCollected(Player player, Set<Vector2> intersectionPoints) {
    gameRef.addScore(scorePlus);
    gameRef.itemGetPool.start(volume: gameRef.sfxVolume);

    final hitPosition = intersectionPoints.isNotEmpty
        ? intersectionPoints.first
        : player.position.clone();
    gameRef.add(
      ScorePlusText(
        position: hitPosition + Vector2(0, -50),
        text: 'SUGAR +$scorePlus',
      ),
    );
  }
}
