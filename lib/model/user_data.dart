import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/character_catalog.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/model/owned_asset.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/services/ulid_service.dart';

class Equipments {
  static const int maxItemSlots = 4;

  const Equipments({
    required this.characterInstanceId,
    required this.skinInstanceId,
    required this.itemSlots,
  });

  /// 각 장착 대상은 카탈로그 ID가 아니라 사용자가 보유한 인스턴스 ULID다.
  final String characterInstanceId;
  final String skinInstanceId;
  final List<String?> itemSlots;

  factory Equipments.initial({
    required List<OwnedCharacter> characters,
    required List<OwnedSkin> skins,
    required List<OwnedItem> items,
  }) {
    final character = characters.firstWhere(
      (owned) => owned.characterId == CharacterCatalog.defaultCharacter.id,
      orElse: () => characters.first,
    );
    final skin = skins.firstWhere(
      (owned) => owned.skinId == CharacterCatalog.defaultSkin.id,
      orElse: () => skins.first,
    );

    String? itemInstanceOf(String itemId) {
      for (final owned in items) {
        if (owned.itemId == itemId) return owned.instanceId;
      }
      return null;
    }

    return Equipments(
      characterInstanceId: character.instanceId,
      skinInstanceId: skin.instanceId,
      itemSlots: [
        itemInstanceOf('wisdom_badge'),
        itemInstanceOf('guardian_core'),
        null,
        null,
      ],
    );
  }

  Equipments copyWith({
    String? characterInstanceId,
    String? skinInstanceId,
    List<String?>? itemSlots,
  }) {
    return Equipments(
      characterInstanceId: characterInstanceId ?? this.characterInstanceId,
      skinInstanceId: skinInstanceId ?? this.skinInstanceId,
      itemSlots: List.unmodifiable(itemSlots ?? this.itemSlots),
    );
  }

  Map<String, dynamic> toJson() => {
        'characterInstanceId': characterInstanceId,
        'skinInstanceId': skinInstanceId,
        'itemSlots': itemSlots,
      };

  factory Equipments.fromJson(
    Map<String, dynamic>? json, {
    required List<OwnedCharacter> characters,
    required List<OwnedSkin> skins,
    required List<OwnedItem> items,
  }) {
    final fallback = Equipments.initial(
      characters: characters,
      skins: skins,
      items: items,
    );
    if (json == null) return fallback;

    final characterIds = characters.map((owned) => owned.instanceId).toSet();
    final skinIds = skins.map((owned) => owned.instanceId).toSet();
    final itemIds = items.map((owned) => owned.instanceId).toSet();

    final savedCharacterInstanceId = json['characterInstanceId'] as String?;
    var skinInstanceId = json['skinInstanceId'] as String?;

    // saveVersion 2 이하는 스킨 카탈로그 ID를 직접 저장했다.
    if (skinInstanceId == null) {
      final legacySkinId = json['playerSkinId'] as String?;
      if (legacySkinId != null) {
        for (final owned in skins) {
          if (owned.skinId == legacySkinId) {
            skinInstanceId = owned.instanceId;
            break;
          }
        }
      }
    }

    final rawSlots = json['itemSlots'] as List<dynamic>?;
    final slots = List<String?>.generate(
      maxItemSlots,
      (index) {
        if (rawSlots == null || index >= rawSlots.length) {
          return fallback.itemSlots[index];
        }
        final id = rawSlots[index] as String?;
        return id != null && itemIds.contains(id) ? id : null;
      },
    );

    return Equipments(
      characterInstanceId: savedCharacterInstanceId != null &&
              characterIds.contains(savedCharacterInstanceId)
          ? savedCharacterInstanceId
          : fallback.characterInstanceId,
      skinInstanceId: skinInstanceId != null && skinIds.contains(skinInstanceId)
          ? skinInstanceId
          : fallback.skinInstanceId,
      itemSlots: List.unmodifiable(slots),
    );
  }
}

class UserData {
  factory UserData({
    String nickname = 'Test01',
    int gold = 10000,
    int diamonds = 5000,
    int exp = 0,
    Equipments? equipments,
    List<OwnedItem>? inventory,
    List<OwnedCharacter>? characters,
    List<OwnedSkin>? skins,
  }) {
    final resolvedInventory = List<OwnedItem>.unmodifiable(
      inventory ?? InitialInventoryCatalog.create(),
    );
    final resolvedCharacters = List<OwnedCharacter>.unmodifiable(
      characters ?? InitialOwnedAssetCatalog.createCharacters(),
    );
    final resolvedSkins = List<OwnedSkin>.unmodifiable(
      skins ?? InitialOwnedAssetCatalog.createSkins(),
    );
    final sourceEquipments = equipments ??
        Equipments.initial(
          characters: resolvedCharacters,
          skins: resolvedSkins,
          items: resolvedInventory,
        );

    final characterIds =
        resolvedCharacters.map((owned) => owned.instanceId).toSet();
    final skinIds = resolvedSkins.map((owned) => owned.instanceId).toSet();
    final itemIds = resolvedInventory.map((owned) => owned.instanceId).toSet();
    final fallback = Equipments.initial(
      characters: resolvedCharacters,
      skins: resolvedSkins,
      items: resolvedInventory,
    );

    final sanitizedSlots = sourceEquipments.itemSlots
        .map((id) => id != null && itemIds.contains(id) ? id : null)
        .toList(growable: false);

    return UserData._(
      nickname: nickname,
      gold: gold,
      diamonds: diamonds,
      exp: exp,
      equipments: Equipments(
        characterInstanceId:
            characterIds.contains(sourceEquipments.characterInstanceId)
                ? sourceEquipments.characterInstanceId
                : fallback.characterInstanceId,
        skinInstanceId: skinIds.contains(sourceEquipments.skinInstanceId)
            ? sourceEquipments.skinInstanceId
            : fallback.skinInstanceId,
        itemSlots: List.unmodifiable(sanitizedSlots),
      ),
      inventory: resolvedInventory,
      characters: resolvedCharacters,
      skins: resolvedSkins,
    );
  }

  const UserData._({
    required this.nickname,
    required this.gold,
    required this.diamonds,
    required this.exp,
    required this.equipments,
    required this.inventory,
    required this.characters,
    required this.skins,
  });

  final String nickname;
  final int gold;
  final int diamonds;
  final int exp;
  final Equipments equipments;
  final List<OwnedItem> inventory;
  final List<OwnedCharacter> characters;
  final List<OwnedSkin> skins;

  OwnedCharacter get equippedCharacter => characters.firstWhere(
        (owned) => owned.instanceId == equipments.characterInstanceId,
        orElse: () => characters.first,
      );

  CharacterDefinition get equippedCharacterDefinition =>
      equippedCharacter.definition;

  AbilityStats characterStatsForStage(String stageCode) =>
      equippedCharacterDefinition.statsForStage(stageCode);

  OwnedSkin get equippedSkin => skins.firstWhere(
        (owned) => owned.instanceId == equipments.skinInstanceId,
        orElse: () => skins.first,
      );

  PlayerSkin get equippedPlayerSkin =>
      CharacterCatalog.skinOf(equippedSkin.skinId);

  List<OwnedItem> get equippedItems {
    final byId = {for (final item in inventory) item.instanceId: item};
    final now = DateTime.now();
    return equipments.itemSlots
        .whereType<String>()
        .map((id) => byId[id])
        .whereType<OwnedItem>()
        .where((item) => item.isUsableAt(now))
        .toList(growable: false);
  }

  UserData copyWith({
    String? nickname,
    int? gold,
    int? diamonds,
    int? exp,
    Equipments? equipments,
    List<OwnedItem>? inventory,
    List<OwnedCharacter>? characters,
    List<OwnedSkin>? skins,
  }) {
    return UserData(
      nickname: nickname ?? this.nickname,
      gold: gold ?? this.gold,
      diamonds: diamonds ?? this.diamonds,
      exp: exp ?? this.exp,
      equipments: equipments ?? this.equipments,
      inventory: inventory ?? this.inventory,
      characters: characters ?? this.characters,
      skins: skins ?? this.skins,
    );
  }

  Map<String, dynamic> toJson() => {
        'saveVersion': 3,
        'nickname': nickname,
        'gold': gold,
        'diamonds': diamonds,
        'exp': exp,
        'equipments': equipments.toJson(),
        'inventory': inventory.map((item) => item.toJson()).toList(),
        'characters':
            characters.map((character) => character.toJson()).toList(),
        'skins': skins.map((skin) => skin.toJson()).toList(),
      };

  factory UserData.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic value, int fallback) =>
        value is num ? value.toInt() : fallback;

    final migratedItemIds = <String, String>{};
    final rawInventory = json['inventory'] as List<dynamic>?;
    final inventory = rawInventory
        ?.whereType<Map>()
        .map((item) {
          final owned = OwnedItem.fromJson(Map<String, dynamic>.from(item));
          if (UlidService.isValid(owned.instanceId, prefix: 'itm')) {
            return owned;
          }
          final nextId = UlidService.generate(prefix: 'itm');
          migratedItemIds[owned.instanceId] = nextId;
          return OwnedItem(
            instanceId: nextId,
            itemId: owned.itemId,
            usageType: owned.usageType,
            acquiredAt: owned.acquiredAt,
            expiresAt: owned.expiresAt,
            usesRemaining: owned.usesRemaining,
          );
        })
        .where((owned) => ItemCatalog.maybeOf(owned.itemId) != null)
        .toList();
    final resolvedInventory = inventory == null || inventory.isEmpty
        ? InitialInventoryCatalog.create()
        : inventory;

    final migratedCharacterIds = <String, String>{};
    final rawCharacters = json['characters'] as List<dynamic>?;
    final characters = rawCharacters
        ?.whereType<Map>()
        .map((item) {
          final owned =
              OwnedCharacter.fromJson(Map<String, dynamic>.from(item));
          if (UlidService.isValid(owned.instanceId, prefix: 'chr')) {
            return owned;
          }
          final nextId = UlidService.generate(prefix: 'chr');
          migratedCharacterIds[owned.instanceId] = nextId;
          return OwnedCharacter(
            instanceId: nextId,
            characterId: owned.characterId,
            acquiredAt: owned.acquiredAt,
          );
        })
        .where(
          (owned) =>
              CharacterCatalog.charactersById.containsKey(owned.characterId),
        )
        .toList();
    final resolvedCharacters = characters == null || characters.isEmpty
        ? InitialOwnedAssetCatalog.createCharacters()
        : characters;

    final migratedSkinIds = <String, String>{};
    final rawSkins = json['skins'] as List<dynamic>?;
    final skins = rawSkins
        ?.whereType<Map>()
        .map((item) {
          final owned = OwnedSkin.fromJson(Map<String, dynamic>.from(item));
          if (UlidService.isValid(owned.instanceId, prefix: 'skn')) {
            return owned;
          }
          final nextId = UlidService.generate(prefix: 'skn');
          migratedSkinIds[owned.instanceId] = nextId;
          return OwnedSkin(
            instanceId: nextId,
            skinId: owned.skinId,
            acquiredAt: owned.acquiredAt,
          );
        })
        .where(
          (owned) => CharacterCatalog.skinsById.containsKey(owned.skinId),
        )
        .toList();
    final resolvedSkins = skins == null || skins.isEmpty
        ? InitialOwnedAssetCatalog.createSkins()
        : skins;

    final rawEquipmentJson = json['equipments'] as Map?;
    final equipmentJson = rawEquipmentJson == null
        ? null
        : Map<String, dynamic>.from(rawEquipmentJson);
    if (equipmentJson != null) {
      final rawSlots = equipmentJson['itemSlots'] as List<dynamic>?;
      if (rawSlots != null) {
        equipmentJson['itemSlots'] = rawSlots
            .map((id) => id is String ? migratedItemIds[id] ?? id : null)
            .toList(growable: false);
      }
      final characterInstanceId =
          equipmentJson['characterInstanceId'] as String?;
      if (characterInstanceId != null) {
        equipmentJson['characterInstanceId'] =
            migratedCharacterIds[characterInstanceId] ?? characterInstanceId;
      }
      final skinInstanceId = equipmentJson['skinInstanceId'] as String?;
      if (skinInstanceId != null) {
        equipmentJson['skinInstanceId'] =
            migratedSkinIds[skinInstanceId] ?? skinInstanceId;
      }
    }

    final equipments = Equipments.fromJson(
      equipmentJson,
      characters: resolvedCharacters,
      skins: resolvedSkins,
      items: resolvedInventory,
    );

    return UserData(
      nickname: json['nickname'] as String? ?? 'Test01',
      gold: toInt(json['gold'], 10000),
      diamonds: toInt(json['diamonds'], 5000),
      exp: toInt(json['exp'], 0),
      equipments: equipments,
      inventory: resolvedInventory,
      characters: resolvedCharacters,
      skins: resolvedSkins,
    );
  }

  @override
  String toString() {
    return 'UserData(nickname: $nickname, gold: $gold, diamonds: $diamonds, '
        'exp: $exp, equippedItems: ${equippedItems.length}, '
        'inventory: ${inventory.length}, characters: ${characters.length}, '
        'skins: ${skins.length})';
  }
}
