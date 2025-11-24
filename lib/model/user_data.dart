class UserData {
  final String nickname;
  final int gold;
  final int diamonds;

  UserData({
    this.nickname = "Test01",
    this.gold = 10000,
    this.diamonds = 5000,
  });

  UserData copyWith({
    String? nickname,
    int? gold,
    int? diamonds,
  }) {
    return UserData(
      nickname: nickname ?? this.nickname,
      gold: gold ?? this.gold,
      diamonds: diamonds ?? this.diamonds
    );
  }
}