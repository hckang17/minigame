import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:mygame/model/character_ability.dart';

/// 모든 스테이지 공통으로 필요한 정보/인터페이스
abstract class BaseStageGame extends FlameGame {
  /// 상단 HUD에 표시할 맵 이름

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
  PlayerAbility get playerAbility;
}