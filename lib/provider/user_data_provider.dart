// lib/provider/user_data_provider.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/model/user_data.dart';
import 'package:mygame/services/hive_service.dart';

// Provider 생성
final userDataProvider =
    StateNotifierProvider<UserDataNotifier, UserData>((ref) {
  return UserDataNotifier();
});

class UserDataNotifier extends StateNotifier<UserData> {
  UserDataNotifier() : super(UserData()) {
    _loadFromHive();
  }

  /// 🔥 앱 시작 시 Hive에서 UserData 한 번 로드
  Future<void> _loadFromHive() async {
    if (!HiveService.checkHive()) {
      debugPrint('[userDataProvider] Hive 박스가 아직 열리지 않음. (load skip)');
      return;
    }

    final loaded = await HiveService.loadUserData();
    state = loaded;
    debugPrint('[userDataProvider] Hive에서 UserData 로드 완료: $state');
  }

  /// 🔥 현재 state를 Hive에 저장
  Future<void> _saveToHive() async {
    if (!HiveService.checkHive()) {
      debugPrint('[userDataProvider] Hive 박스가 열리지 않아 저장 건너뜀.');
      return;
    }

    final ok = await HiveService.saveUserData(state);
    if (!ok) {
      debugPrint('[userDataProvider] UserData 저장 실패...');
    }
  }

  // ─────────────── setter (변동 시마다 Hive에 저장) ───────────────

  /// 플레이어 스킨 변경
  void setPlayerSkin(PlayerSkin skin) {
    state = state.copyWith(
      equipments: state.equipments.copyWith(
        playerSkin: skin,
      ),
    );
    _saveToHive();
    debugPrint("[userDataProvider] PlayerSkin 변경: ${skin.id}");
  }

  // 닉네임 변경
  void setNickname(String nickname) {
    state = state.copyWith(nickname: nickname);
    _saveToHive(); // 🔥 변경될 때마다 저장
    debugPrint("[userDataProvider] 닉네임 변경: $nickname");
  }

  // 골드 변경 (직접 세팅)
  void setGold(int gold) {
    state = state.copyWith(gold: gold);
    _saveToHive();
    debugPrint("[userDataProvider] Gold 변경: $gold");
  }

  // 골드 증감 (아이템 구매, 보상 수령 등에 사용하면 좋음)
  void addGold(int amount) {
    state = state.copyWith(gold: state.gold + amount);
    _saveToHive();
    debugPrint(
      "[userDataProvider] Gold 증감: $amount → 현재 Gold: ${state.gold}",
    );
  }

  // 다이아 변경
  void setDiamonds(int diamonds) {
    state = state.copyWith(diamonds: diamonds);
    _saveToHive();
    debugPrint("[userDataProvider] Diamonds 변경: $diamonds");
  }

  // 다이아 증감
  void addDiamonds(int amount) {
    state = state.copyWith(diamonds: state.diamonds + amount);
    _saveToHive();
    debugPrint(
      "[userDataProvider] Diamonds 증감: $amount → 현재 Diamonds: ${state.diamonds}",
    );
  }

  // 경험치 변경 (직접 세팅)
  void setExp(int exp) {
    state = state.copyWith(exp: exp);
    _saveToHive();
    debugPrint("[userDataProvider] Exp 변경: $exp");
  }

  // 경험치 증가 (게임 결과 적용 시 쓰기 좋음)
  void addExp(int amount) {
    state = state.copyWith(exp: state.exp + amount);
    _saveToHive();
    debugPrint(
      "[userDataProvider] Exp 증가: +$amount → 현재 Exp: ${state.exp}",
    );
  }

  // ─────────────── 게터 ───────────────

  String get nickname => state.nickname;
  int get gold => state.gold;
  int get diamonds => state.diamonds;
  int get exp => state.exp;
  Equipments get equipments => state.equipments;
  PlayerSkin get equippedPlayerSkin => state.equipments.playerSkin;
}
