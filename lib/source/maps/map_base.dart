import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/item_effect_activation.dart';

/// 모든 스테이지 공통으로 필요한 정보/인터페이스
abstract class BaseStageGame extends FlameGame {
  // ───────── HUD / 상태 인터페이스 ─────────

  /// 타이머 / 점수 / HP / 게임오버 상태 / BonusGold / BonusExp (맵에서 획득한)
  ValueNotifier<Duration> get elapsedTime;
  ValueNotifier<int> get score;
  ValueNotifier<double> get playerHpRatio;
  ValueNotifier<bool> get isGameOverNotifier;
  ValueNotifier<int> get bonusGold;
  ValueNotifier<int> get bonusExp;

  /// 🔥 HP 숫자 노출용 - HUD에서 사용할 공통 인터페이스
  ValueNotifier<int> get playerCurrentHp;
  ValueNotifier<int> get playerMaxHp;

  /// 게임오버 오버레이에 넘길 플레이어 능력치
  AbilityStats get playerAbility;
  AbilityStats get rewardAbility => playerAbility;

  /// 게임 도중 발생하는 조건부 아이템 효과 이벤트.
  Stream<ItemEffectActivation> get itemEffectActivations;

  /// 게임 종료 시 최종 보상에 반영된 조건부 아이템 효과.
  List<ItemEffectActivation> get resultItemEffectActivations;

  // ───────── 배경 이미지 공통 설정 ─────────

  /// 각 맵에서 사용할 배경 이미지 경로
  /// 예) 'images/backgrounds/map1_bg.png'
  String? get backgroundPath => null;

  /// 배경을 좌우로 살짝 움직이는 연출을 사용할지 여부
  bool get enableBackgroundMotion => false;

  /// 배경 좌우 움직임 속도 (라디안/초, sin 파형의 속도)
  double get backgroundMotionSpeed => 0.5;

  /// 배경 좌우 움직임 범위 비율 (0.0 ~ 1.0)
  /// 1.0 이면 "잘리지 않는 최대 범위"까지 사용
  double get backgroundMotionAmplitudeFactor => 1.0;

  // 실제 배경 컴포넌트
  SpriteComponent? _background;
  double _bgMaxOffsetX = 0.0; // 잘리지 않는 최대 X 오프셋
  double _bgTime = 0.0; // 배경 움직임용 시간 누적

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // 공통 배경 로딩
    if (backgroundPath != null) {
      await _loadBackground();
    }
  }

  /// cover 방식으로 배경을 로드하여 화면을 꽉 채우되,
  /// 비율은 유지한다 (CSS background-size: cover 와 동일한 느낌).
  Future<void> _loadBackground() async {
    final path = backgroundPath;
    if (path == null) return;

    final sprite = await loadSprite(path);
    final imageSize = sprite.srcSize; // 원본 이미지 크기 (Vector2)

    // 화면(size)에 맞는 scale 계산 (cover)
    final scaleX = size.x / imageSize.x;
    final scaleY = size.y / imageSize.y;
    final scale = math.max(scaleX, scaleY);

    final scaledSize = imageSize * scale;

    // 좌우로 움직여도 화면이 비지 않기 위한 최대 오프셋
    _bgMaxOffsetX = math.max(0, (scaledSize.x - size.x) / 2);

    _background = SpriteComponent(
      sprite: sprite,
      position: size / 2, // 가운데 정렬
      anchor: Anchor.center,
    )
      ..scale = Vector2.all(scale)
      ..priority = -100; // Player/Enemy 뒤에 깔리도록

    add(_background!);
  }

  /// 게임(스테이지)이 실제로 시작되었는지 여부
  bool isStageStarted = false;

  /// GamePage에서 타이핑 끝난 후 호출
  void startStage() {
    isStageStarted = true;
  }

  /// 화면 사이즈가 바뀌었을 때(웹 리사이즈 등) 배경도 다시 맞춰준다.
  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);

    if (_background != null) {
      final sprite = _background!.sprite;
      if (sprite == null) return;

      final imageSize = sprite.srcSize;
      final scaleX = size.x / imageSize.x;
      final scaleY = size.y / imageSize.y;
      final scale = math.max(scaleX, scaleY);
      final scaledSize = imageSize * scale;

      _bgMaxOffsetX = math.max(0, (scaledSize.x - size.x) / 2);

      _background!
        ..position = size / 2
        ..scale = Vector2.all(scale);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // 배경 좌우 움직임 (선택 사항)
    // ✅ 스테이지 시작 후에만 배경을 움직인다
    if (isStageStarted &&
        enableBackgroundMotion &&
        _background != null &&
        _bgMaxOffsetX > 0) {
      _bgTime += dt;
      final amplitude = _bgMaxOffsetX * backgroundMotionAmplitudeFactor;
      final offsetX = math.sin(_bgTime * backgroundMotionSpeed) * amplitude;
      _background!.position = size / 2 + Vector2(offsetX, 0);
    }
  }
}
