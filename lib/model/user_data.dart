class UserData {
  final String nickname;
  final int gold;
  final int diamonds;
  final int exp;

  UserData({
    this.nickname = "Test01",
    this.gold = 10000,
    this.diamonds = 5000,
    this.exp = 0,
  });

  UserData copyWith({
    String? nickname,
    int? gold,
    int? diamonds,
    int? exp,
  }) {
    return UserData(
      nickname: nickname ?? this.nickname,
      gold: gold ?? this.gold,
      diamonds: diamonds ?? this.diamonds,
      exp: exp ?? this.exp,
    );
  }

  // 🔥 Hive 저장용 직렬화
  Map<String, dynamic> toJson() {
    return {
      'nickname': nickname,
      'gold': gold,
      'diamonds': diamonds,
      'exp': exp,
      // 나중에 item, mapRecord 등 추가되면 여기만 늘리면 됨
    };
  }

  // 🔥 Hive 로드용 역직렬화
  factory UserData.fromJson(Map<String, dynamic> json) {
    // json 값이 num으로 들어와도 안전하게 int로 캐스팅
    int _toInt(dynamic v, int defaultValue) {
      if (v == null) return defaultValue;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return defaultValue;
    }

    return UserData(
      nickname: json['nickname'] ?? "Test01",
      gold: _toInt(json['gold'], 10000),
      diamonds: _toInt(json['diamonds'], 5000),
      exp: _toInt(json['exp'], 0),
    );
  }

  @override
  String toString() {
    return 'UserData(nickname: $nickname, gold: $gold, diamonds: $diamonds, exp: $exp)';
  }
}
