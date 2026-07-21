class ItemAbility {
  final int score;
  final int hp;
  final int gold;
  final int exp;

  const ItemAbility({
    this.score = 0,
    this.hp = 0,
    this.gold = 0,
    this.exp = 0,
  });

  static const none = ItemAbility();
}
