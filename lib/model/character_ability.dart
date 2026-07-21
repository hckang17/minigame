class PlayerAbility {
  /// 최대 체력
  final int maxHp;

  /// 이동 속도 (px/sec)
  final double moveSpeed;

  /// 골드/경험치 보너스 (0.2 = +20%)
  final double goldBonusRate;
  final double expBonusRate;
  final int goldBonus;
  final int expBonus;

  const PlayerAbility({
    this.maxHp = 3,
    this.moveSpeed = 260.0,
    this.goldBonusRate = 0.0,
    this.goldBonus = 0,
    this.expBonusRate = 0.0,
    this.expBonus = 0,
  });

  PlayerAbility copyWith({
    int? maxHp,
    double? moveSpeed,
    double? goldBonusRate,
    double? expBonusRate,
    int? goldBonus,
    int? expBonus,
  }) {
    return PlayerAbility(
      maxHp: maxHp ?? this.maxHp,
      moveSpeed: moveSpeed ?? this.moveSpeed,
      goldBonusRate: goldBonusRate ?? this.goldBonusRate,
      expBonusRate: expBonusRate ?? this.expBonusRate,
      goldBonus: goldBonus ?? this.goldBonus,
      expBonus: expBonus ?? this.expBonus,
    );
  }

  // SkinAbility 같은 보정치를 더해줄 때 쓰기 좋은 헬퍼
  PlayerAbility addBonus({
    int maxHpBonus = 0,
    double moveSpeedBonus = 0.0,
    double goldBonusRateBonus = 0.0,
    double expBonusRateBonus = 0.0,
    int goldBonusBonus = 0,
    int expBonusBonus = 0,
  }) {
    return PlayerAbility(
      maxHp: maxHp + maxHpBonus,
      moveSpeed: moveSpeed + moveSpeedBonus,
      goldBonusRate: goldBonusRate + goldBonusRateBonus,
      goldBonus: goldBonus + goldBonusBonus,
      expBonusRate: expBonusRate + expBonusRateBonus,
      expBonus: expBonus + expBonusBonus,
    );
  }

  @override
  String toString() {
    return 'PlayerAbility(maxHp: $maxHp, moveSpeed: $moveSpeed, '
        'goldBonusRate: $goldBonusRate, expBonusRate: $expBonusRate'
        'goldBonus: $goldBonus, expBonus: $expBonus)';
  }
}
