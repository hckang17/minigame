import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/model/character_ability.dart';
import 'package:mygame/services/calculate_reward.dart';

void main() {
  group('RewardCalculator', () {
    test('생존 시간으로 기본 보상을 계산한다', () {
      final reward = RewardCalculator.calculate(
        elapsedTime: const Duration(seconds: 12),
        ability: const PlayerAbility(),
      );

      expect(reward.baseGold, 1200);
      expect(reward.baseExp, 120);
      expect(reward.gold, 1200);
      expect(reward.exp, 120);
    });

    test('고정 보너스를 더한 뒤 비율 보너스를 적용한다', () {
      final reward = RewardCalculator.calculate(
        elapsedTime: const Duration(seconds: 10),
        ability: const PlayerAbility(
          goldBonus: 100,
          goldBonusRate: 0.3,
          expBonus: 20,
          expBonusRate: 0.5,
        ),
      );

      expect(reward.gold, 1430);
      expect(reward.exp, 180);
      expect(reward.bonusGold, 430);
      expect(reward.bonusExp, 80);
    });

    test('음수 보상은 0으로 제한한다', () {
      final reward = RewardCalculator.calculate(
        elapsedTime: Duration.zero,
        ability: const PlayerAbility(goldBonus: -100, expBonus: -10),
      );

      expect(reward.gold, 0);
      expect(reward.exp, 0);
    });
  });
}
