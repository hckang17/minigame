/// 캐릭터 기본 수치, 스킨 보정, 아이템 보정을 같은 형태로 표현하는 불변 값 객체.
class AbilityStats {
  const AbilityStats({
    this.maxHp = 0,
    this.moveSpeed = 0,
    this.goldBonusRate = 0,
    this.expBonusRate = 0,
    this.goldBonus = 0,
    this.expBonus = 0,
  });

  factory AbilityStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return zero;
    return AbilityStats(
      maxHp: (json['maxHp'] as num?)?.toInt() ?? 0,
      moveSpeed: (json['moveSpeed'] as num?)?.toDouble() ?? 0,
      goldBonusRate: (json['goldBonusRate'] as num?)?.toDouble() ?? 0,
      expBonusRate: (json['expBonusRate'] as num?)?.toDouble() ?? 0,
      goldBonus: (json['goldBonus'] as num?)?.toInt() ?? 0,
      expBonus: (json['expBonus'] as num?)?.toInt() ?? 0,
    );
  }

  static const zero = AbilityStats();

  final int maxHp;
  final double moveSpeed;
  final double goldBonusRate;
  final double expBonusRate;
  final int goldBonus;
  final int expBonus;

  AbilityStats add(AbilityStats other) {
    return AbilityStats(
      maxHp: maxHp + other.maxHp,
      moveSpeed: moveSpeed + other.moveSpeed,
      goldBonusRate: goldBonusRate + other.goldBonusRate,
      expBonusRate: expBonusRate + other.expBonusRate,
      goldBonus: goldBonus + other.goldBonus,
      expBonus: expBonus + other.expBonus,
    );
  }

  AbilityStats addValues({
    int maxHp = 0,
    double moveSpeed = 0,
    double goldBonusRate = 0,
    double expBonusRate = 0,
    int goldBonus = 0,
    int expBonus = 0,
  }) {
    return add(
      AbilityStats(
        maxHp: maxHp,
        moveSpeed: moveSpeed,
        goldBonusRate: goldBonusRate,
        expBonusRate: expBonusRate,
        goldBonus: goldBonus,
        expBonus: expBonus,
      ),
    );
  }

  @override
  String toString() {
    return 'AbilityStats(maxHp: $maxHp, moveSpeed: $moveSpeed, '
        'goldBonusRate: $goldBonusRate, expBonusRate: $expBonusRate, '
        'goldBonus: $goldBonus, expBonus: $expBonus)';
  }
}
