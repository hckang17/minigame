import 'package:mygame/model/ability/ability_stats.dart';

class GameReward {
  final int baseGold;
  final int baseExp;
  final int gold;
  final int exp;

  const GameReward({
    required this.baseGold,
    required this.baseExp,
    required this.gold,
    required this.exp,
  });

  int get bonusGold => gold - baseGold;
  int get bonusExp => exp - baseExp;
}

class RewardCalculator {
  const RewardCalculator._();

  static GameReward calculate({
    required Duration elapsedTime,
    required AbilityStats ability,
  }) {
    final seconds = elapsedTime.inSeconds;
    final baseGold = seconds * 100;
    final baseExp = seconds * 10;

    return GameReward(
      baseGold: baseGold,
      baseExp: baseExp,
      gold: _applyBonus(
        base: baseGold,
        flatBonus: ability.goldBonus,
        rateBonus: ability.goldBonusRate,
      ),
      exp: _applyBonus(
        base: baseExp,
        flatBonus: ability.expBonus,
        rateBonus: ability.expBonusRate,
      ),
    );
  }

  static int _applyBonus({
    required int base,
    required int flatBonus,
    required double rateBonus,
  }) {
    final result = ((base + flatBonus) * (1 + rateBonus)).toInt();
    return result < 0 ? 0 : result;
  }
}
