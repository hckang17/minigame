class SkinAbility {
  /// HP 추가량 (+2 이런 식)
  final int maxHpBonus;

  /// 이동 속도 추가량 (+20 이런 식)
  final double moveSpeedBonus;

  /// 보너스 비율 (0.2 = +20%)
  final double goldBonusRateBonus;
  final double expBonusRateBonus;
  final int goldBonus;
  final int expBonus;

  const SkinAbility({
    this.maxHpBonus = 0,
    this.moveSpeedBonus = 0.0,
    this.goldBonusRateBonus = 0.0,
    this.expBonusRateBonus = 0.0,
    this.goldBonus = 0,
    this.expBonus = 0,
  });

  static const none = SkinAbility();
}
