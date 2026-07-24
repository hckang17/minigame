// lib/provider/user_data_provider.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/model/character_catalog.dart';
import 'package:mygame/model/owned_asset.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/model/user_data.dart';
import 'package:mygame/services/hive_service.dart';
import 'package:mygame/services/item_effect_engine.dart';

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

  /// 사용자가 보유한 스킨 인스턴스를 장착한다.
  bool equipSkin(String instanceId) {
    if (!state.skins.any((skin) => skin.instanceId == instanceId)) {
      return false;
    }
    state = state.copyWith(
      equipments: state.equipments.copyWith(
        skinInstanceId: instanceId,
      ),
    );
    _saveToHive();
    debugPrint('[userDataProvider] Skin instance 변경: $instanceId');
    return true;
  }

  /// 사용자가 보유한 캐릭터 인스턴스를 장착한다.
  bool equipCharacter(String instanceId) {
    if (!state.characters.any(
      (character) => character.instanceId == instanceId,
    )) {
      return false;
    }
    state = state.copyWith(
      equipments: state.equipments.copyWith(
        characterInstanceId: instanceId,
      ),
    );
    _saveToHive();
    debugPrint('[userDataProvider] Character instance 변경: $instanceId');
    return true;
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

  ItemEquipResult equipItem(String instanceId) {
    final candidate = state.inventory
        .where((item) => item.instanceId == instanceId)
        .firstOrNull;
    if (candidate == null) {
      return const ItemEquipResult.failure('보유하지 않은 아이템입니다.');
    }

    final equipped = state.equippedItems;
    final result = ItemLoadout.validateEquip(
      candidate: candidate,
      equipped: equipped,
    );
    if (!result.success) return result;

    final slots = [...state.equipments.itemSlots];
    final emptyIndex = slots.indexOf(null);
    if (emptyIndex < 0) {
      return const ItemEquipResult.failure('아이템은 최대 4개까지 장착할 수 있습니다.');
    }
    slots[emptyIndex] = instanceId;
    state = state.copyWith(
      equipments: state.equipments.copyWith(itemSlots: slots),
    );
    _saveToHive();
    return result;
  }

  /// 시스템 카탈로그의 아이템을 사용자 인벤토리에 새 인스턴스로 지급한다.
  OwnedItem grantItem({
    required String itemId,
    ItemUsageType usageType = ItemUsageType.unlimited,
    Duration? duration,
    int? maxUses,
  }) {
    final catalogItem = ItemCatalog.maybeOf(itemId);
    if (catalogItem == null) {
      throw ArgumentError.value(itemId, 'itemId', 'Unknown catalog item');
    }
    if (!catalogItem.enabled) {
      throw StateError('비활성화된 아이템은 새로 지급할 수 없습니다: $itemId');
    }
    final owned = OwnedItem.grant(
      itemId: itemId,
      usageType: usageType,
      duration: duration,
      maxUses: maxUses,
    );
    state = state.copyWith(inventory: [...state.inventory, owned]);
    _saveToHive();
    return owned;
  }

  OwnedSkin grantSkin(String skinId) {
    if (!CharacterCatalog.skinsById.containsKey(skinId)) {
      throw ArgumentError.value(skinId, 'skinId', 'Unknown catalog skin');
    }
    final owned = OwnedSkin.grant(skinId: skinId);
    state = state.copyWith(skins: [...state.skins, owned]);
    _saveToHive();
    return owned;
  }

  OwnedCharacter grantCharacter(String characterId) {
    final character = CharacterCatalog.charactersById[characterId];
    if (character == null) {
      throw ArgumentError.value(
        characterId,
        'characterId',
        'Unknown catalog character',
      );
    }
    if (!character.enabled) {
      throw StateError(
        '비활성화된 캐릭터는 새로 지급할 수 없습니다: $characterId',
      );
    }
    final owned = OwnedCharacter.grant(characterId: characterId);
    state = state.copyWith(characters: [...state.characters, owned]);
    _saveToHive();
    return owned;
  }

  void unequipItemAt(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= Equipments.maxItemSlots) return;
    final slots = [...state.equipments.itemSlots];
    slots[slotIndex] = null;
    state = state.copyWith(
      equipments: state.equipments.copyWith(itemSlots: slots),
    );
    _saveToHive();
  }

  /// 스테이지 입장 1회당 횟수제 아이템의 사용 횟수를 1 차감한다.
  void consumeEquippedItemUses() {
    final equippedIds = state.equipments.itemSlots.whereType<String>().toSet();
    var changed = false;
    final nextInventory = state.inventory.map((owned) {
      if (!equippedIds.contains(owned.instanceId)) return owned;
      if (owned.usageType != ItemUsageType.countLimited) return owned;
      changed = true;
      return owned.consumeUse();
    }).toList(growable: false);
    if (!changed) return;
    final now = DateTime.now();
    final byInstanceId = {
      for (final item in nextInventory) item.instanceId: item,
    };
    final nextSlots = state.equipments.itemSlots.map((instanceId) {
      if (instanceId == null) return null;
      return byInstanceId[instanceId]?.isUsableAt(now) ?? false
          ? instanceId
          : null;
    }).toList(growable: false);
    state = state.copyWith(
      inventory: nextInventory,
      equipments: state.equipments.copyWith(itemSlots: nextSlots),
    );
    _saveToHive();
  }

  // ─────────────── 게터 ───────────────

  String get nickname => state.nickname;
  int get gold => state.gold;
  int get diamonds => state.diamonds;
  int get exp => state.exp;
  Equipments get equipments => state.equipments;
  PlayerSkin get equippedPlayerSkin => state.equippedPlayerSkin;
}
