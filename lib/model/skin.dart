/// 스킨 설정
import 'package:mygame/model/skin_ability.dart';

class PlayerSkin {
  final String id;          // "default", "red_knight" 같은 고유 ID
  final String name;        // UI 표기용
  final String spritePath;  // 스프라이트 이미지 경로

  final SkinAbility skinAbility;

    // 🔥 애니메이션 설정용 (옵션)
  final int? frameWidth;
  final int? frameHeight;
  final int? frameCount;
  final double? stepTime; // 초 단위, 한 프레임 유지 시간

  const PlayerSkin({
    required this.id,
    required this.name,
    required this.spritePath,
    this.skinAbility = SkinAbility.none,
    this.frameWidth,
    this.frameHeight,
    this.frameCount,
    this.stepTime,
  });

  bool get isAnimated =>
      frameWidth != null &&
      frameHeight != null &&
      frameCount != null &&
      (frameCount ?? 0) > 1;

  /// ✅ 기본 스킨 (처음 시작했을 때 장착되는 스킨)
  static const PlayerSkin defaultSkin = PlayerSkin(
    id: 'default',
    name: '기본 스킨',
    spritePath: 'player_skin/default_skin/right_direction.png', // TODO: 네가 실제 리소스 경로에 맞게 수정
    skinAbility: SkinAbility(maxHpBonus: 5),
  );

  /// ✅ 게임 내에서 사용할 수 있는 모든 스킨 목록
  ///   나중에 스킨 늘어나면 여기만 추가하면 됨.
  static const List<PlayerSkin> allSkins = [
    defaultSkin,
    PlayerSkin(
      id: 'test_skin',
      name: '테스트 스킨1',
      spritePath: 'player_skin/default_skin/left_direction.png',
      skinAbility: SkinAbility(
        maxHpBonus: -5,
        moveSpeedBonus: 0,
        goldBonus: 100,
        goldBonusRateBonus: 0.3,
        expBonus: 20,
        expBonusRateBonus: 0.3,
        ),
    ),
    PlayerSkin(
      id: 'HPMaxSkin',
      name: '테스트 스킨2',
      spritePath: 'player_skin/default_skin/right_direction.png',
      skinAbility: SkinAbility(
        maxHpBonus: 20,
        moveSpeedBonus: 10,
        goldBonus: 100,
        goldBonusRateBonus: 0.3,
        expBonus: 20,
        expBonusRateBonus: 0.3,
        ),
    ),
    // 예시:
    // PlayerSkin(
    //   id: 'red_knight',
    //   name: '레드 나이트',
    //   spritePath: 'character/red_knight.png',
    //   skinAbility: SkinAbility(
    //     maxHpBonus: 5,
    //     moveSpeedBonus: 10,
    //   ),
    // ),
  ];

  /// ✅ 저장된 skinId로부터 PlayerSkin 찾기 (없으면 default 반환)
  static PlayerSkin fromId(String id) {
    try {
      return allSkins.firstWhere((skin) => skin.id == id);
    } catch (_) {
      return defaultSkin;
    }
  }

  @override
  String toString() {
    return 'PlayerSkin(id: $id, name: $name)';
  }
}
