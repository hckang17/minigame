// lib/model/user_data.dart
import 'package:mygame/model/skin.dart'; // PlayerSkin 여기서 정의된다고 가정

/// 앞으로 스킨, 무기, 아이템 등 전부 여기로
class Equipments {
  final PlayerSkin playerSkin;

  const Equipments({
    required this.playerSkin,
  });

  /// 기본 장착 상태 (처음 시작했을 때)
  factory Equipments.initial() {
    return const Equipments(
      // ⚠️ PlayerSkin 쪽에 defaultSkin 같은 거 하나 정의해두는 걸 추천
      playerSkin: PlayerSkin.defaultSkin,
    );
  }

  Equipments copyWith({
    PlayerSkin? playerSkin,
  }) {
    return Equipments(
      playerSkin: playerSkin ?? this.playerSkin,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      // ⚠️ 아래 구현은 skin.dart 구조에 맞게 수정 필요
      // 예시: PlayerSkin이 id 필드를 가진다고 가정
      'playerSkinId': playerSkin.id,
    };
  }

  factory Equipments.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return Equipments.initial();
    }

    final skinId = json['playerSkinId'] as String?;
    // ⚠️ PlayerSkin.fromId(...) 는 skin.dart에 구현 필요
    return Equipments(
      playerSkin: PlayerSkin.fromId(
        skinId ?? PlayerSkin.defaultSkin.id,
      ),
    );
  }
}

class UserData {
  final String nickname;
  final int gold;
  final int diamonds;
  final int exp;

  /// 🔥 현재 장착 정보 (스킨, 무기, 기타 등등)
  final Equipments equipments;

  UserData({
    this.nickname = "Test01",
    this.gold = 10000,
    this.diamonds = 5000,
    this.exp = 0,
    Equipments? equipments,
  }) : equipments = equipments ?? Equipments.initial();

  UserData copyWith({
    String? nickname,
    int? gold,
    int? diamonds,
    int? exp,
    Equipments? equipments,
  }) {
    return UserData(
      nickname: nickname ?? this.nickname,
      gold: gold ?? this.gold,
      diamonds: diamonds ?? this.diamonds,
      exp: exp ?? this.exp,
      equipments: equipments ?? this.equipments,
    );
  }

  // 🔥 Hive 저장용 직렬화
  Map<String, dynamic> toJson() {
    return {
      'nickname': nickname,
      'gold': gold,
      'diamonds': diamonds,
      'exp': exp,
      'equipments': equipments.toJson(),
    };
  }

  // 🔥 Hive 로드용 역직렬화
  factory UserData.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v, int defaultValue) {
      if (v == null) return defaultValue;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return defaultValue;
    }

    return UserData(
      nickname: json['nickname'] ?? "Test01",
      gold: toInt(json['gold'], 10000),
      diamonds: toInt(json['diamonds'], 5000),
      exp: toInt(json['exp'], 0),
      equipments: Equipments.fromJson(
        json['equipments'] as Map<String, dynamic>?,
      ),
    );
  }

  @override
  String toString() {
    return 'UserData(nickname: $nickname, gold: $gold, diamonds: $diamonds, exp: $exp, equipments: $equipments)';
  }
}
