import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/maps/map1/map1.dart';
import 'package:mygame/source/maps/map1/map1_assets_const.dart';
import 'package:mygame/source/player_hitbox.dart';
import 'package:mygame/source/widget/game_text_effect.dart';

/// 🍰 Map1 전용 플러스 아이템: SugarCream
/// - 아래로 떨어지면서 좌우로 흔들흔들 회전
/// - Player와 충돌 시 점수 증가 + 이펙트 + 사운드
class SugarCream extends InteractableObject with HasGameRef<Map1Game> {
  static const List<String> audioAssets = [
    Map1Assets.itemGetSfx,
  ];

  static const List<String> imageAssets = [
    Map1Assets.sugarCreamSkin,
  ];

  /// 이 SugarCream을 먹었을 때 증가하는 점수
  final int scorePlus;

  late AudioPool _getEffect;

  // 👇 흔들림 관련 파라미터
  // double _wobbleTime = 0.0;
  static const double _maxAngle = math.pi / 6;   // 최대 회전 각도 (±30도)
  static const double _wobblePeriod = 1.2;       // 한 번 왔다갔다 하는 데 걸리는 시간(초)

  SugarCream({
    required Vector2 initialPosition,
    this.scorePlus = 1,
    Vector2? size,
    Vector2? velocity,
    InteractableHitboxShape hitboxShape = InteractableHitboxShape.rectangle,
  }) : super(
          position: initialPosition,
          size: size ?? Vector2(24, 32),                    // 3:4 비율 (말한대로 24x32로 맞춤)
          velocity: velocity ?? Vector2(0, 160),             
          spritePath: Map1Assets.sugarCreamSkin,          // 고정 스킨 경로
          hitboxShape: hitboxShape,                         // 필요시 rect로 바꿀 수 있음
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _getEffect = await FlameAudio.createPool(
      Map1Assets.itemGetSfx,
      maxPlayers: 5,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);

    // 👇 1) 좌우로 흔들흔들 회전 (angle 제어)
    // _wobbleTime += dt;

    final elapsed = gameRef.elapsedTime.value;         // Duration
    final t = elapsed.inMilliseconds / 1000.0;         // 초 단위 double

    const double omega = 2 * math.pi / _wobblePeriod;  // 각속도
    angle = math.sin(t * omega) * _maxAngle;

    // -maxAngle ~ +maxAngle 사이에서 sin으로 왕복
    // angle = math.sin(_wobbleTime * omega) * _maxAngle;

    // 👇 2) 화면 밖으로 완전히 나가면 제거
    if (position.y - size.y / 2 > gameRef.size.y + 40) {
      removeFromParent();
    }

    if (position.y + size.y / 2 < -300) {
      removeFromParent();
    }

    if (position.x - size.x / 2 > gameRef.size.x + 40) {
      removeFromParent();
    }

    if (position.x + size.x / 2 < -40) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    print('[Map1SugarCream] onCollision 호출!!');

    // Player와 충돌했을 때만 처리
    if (other is Map1Player) {
      // 1) 점수 증가
      gameRef.addScore(scorePlus);

      // 2) 효과음 재생
      _getEffect.start(volume: gameRef.sfxVolume);

      // 3) 충돌 위치에 텍스트 이펙트 추가
      final hitPosition = intersectionPoints.isNotEmpty
          ? intersectionPoints.first
          : other.position.clone();

      gameRef.add(
        ScorePlusText(
          position: hitPosition + Vector2(0, -50),
          text: 'SUGAR +$scorePlus',
        ),
      );

      // 4) 아이템은 획득 후 제거
      removeFromParent();
    }
  }
}

/*

***파라미터 튜닝팁***

더 빨리 흔들리고 싶다
→ _wobblePeriod 줄이기 (예: 1.2 → 0.8)

더 작게/크게 흔들리고 싶다
→ _maxAngle 조절 (예: math.pi / 12 ≈ 15도, math.pi / 4 ≈ 45도)

흔들림 없이 직선으로 떨어뜨리고 싶을 때는
→ angle = 0; 고정 or _wobbleTime/angle 관련 부분 주석 처리

*/