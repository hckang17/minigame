import 'dart:collection';

import 'package:mygame/model/ability/ability.dart';
import 'package:mygame/services/ulid_service.dart';

enum ItemRarity { normal, rare, epic, unique, legendary }

extension ItemRarityLabel on ItemRarity {
  String get label => switch (this) {
        ItemRarity.normal => '노멀',
        ItemRarity.rare => '레어',
        ItemRarity.epic => '에픽',
        ItemRarity.unique => '유니크',
        ItemRarity.legendary => '레전더리',
      };

  String get frameAssetPath => 'assets/images/items/frames/$name.png';
}

enum ItemUsageType { unlimited, timeLimited, countLimited }

extension ItemUsageTypeLabel on ItemUsageType {
  String get label => switch (this) {
        ItemUsageType.unlimited => '무제한',
        ItemUsageType.timeLimited => '기간제',
        ItemUsageType.countLimited => '횟수제',
      };
}

/// 시스템에 존재하는 아이템 종류의 정적 정의다.
///
/// 사용기간과 사용횟수는 획득 시 [OwnedItem]에 부여되므로 포함하지 않는다.
class ItemDefinition {
  const ItemDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.iconKey,
    required this.iconAssetPath,
    required this.rarity,
    required this.mainAbilityId,
    this.secondaryAbilityIds = const [],
    this.conflictingItemIds = const {},
    this.exclusiveGroup,
    this.tags = const {},
    this.enabled = true,
    this.sortOrder = 0,
  });

  factory ItemDefinition.fromJson(Map<String, dynamic> json) {
    return ItemDefinition(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      iconKey: json['iconKey'] as String,
      iconAssetPath: json['iconAssetPath'] as String,
      rarity: ItemRarity.values.byName(json['rarity'] as String),
      mainAbilityId: json['mainAbilityId'] as String,
      secondaryAbilityIds: List.unmodifiable(
        (json['secondaryAbilityIds'] as List<dynamic>? ?? const [])
            .whereType<String>(),
      ),
      conflictingItemIds: Set.unmodifiable(
        (json['conflictingItemIds'] as List<dynamic>? ?? const [])
            .whereType<String>(),
      ),
      exclusiveGroup: json['exclusiveGroup'] as String?,
      tags: Set.unmodifiable(
        (json['tags'] as List<dynamic>? ?? const []).whereType<String>(),
      ),
      enabled: json['enabled'] as bool? ?? true,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String name;
  final String description;
  final String iconKey;
  final String iconAssetPath;
  final ItemRarity rarity;
  final String mainAbilityId;
  final List<String> secondaryAbilityIds;
  final Set<String> conflictingItemIds;
  final String? exclusiveGroup;
  final Set<String> tags;
  final bool enabled;
  final int sortOrder;
}

/// [ItemDefinition]과 [ItemAbilityCatalog]를 조합한 런타임 아이템.
class GameItem {
  GameItem._({
    required this.id,
    required this.name,
    required this.description,
    required this.iconKey,
    required this.iconAssetPath,
    required this.rarity,
    required this.mainAbility,
    required this.secondaryAbilities,
    required this.conflictingItemIds,
    required this.exclusiveGroup,
    required this.tags,
    required this.enabled,
    required this.sortOrder,
  });

  factory GameItem.fromDefinition(ItemDefinition definition) {
    return GameItem._(
      id: definition.id,
      name: definition.name,
      description: definition.description,
      iconKey: definition.iconKey,
      iconAssetPath: definition.iconAssetPath,
      rarity: definition.rarity,
      mainAbility: ItemAbilityCatalog.of(definition.mainAbilityId),
      secondaryAbilities: List.unmodifiable(
        definition.secondaryAbilityIds.map(ItemAbilityCatalog.of),
      ),
      conflictingItemIds: definition.conflictingItemIds,
      exclusiveGroup: definition.exclusiveGroup,
      tags: definition.tags,
      enabled: definition.enabled,
      sortOrder: definition.sortOrder,
    );
  }

  final String id;
  final String name;
  final String description;
  final String iconKey;
  final String iconAssetPath;
  final ItemRarity rarity;
  final Set<String> conflictingItemIds;
  final String? exclusiveGroup;
  final Set<String> tags;
  final bool enabled;
  final int sortOrder;
  final ItemAbility mainAbility;
  final List<ItemAbility> secondaryAbilities;

  List<ItemAbility> get abilities => [mainAbility, ...secondaryAbilities];
}

/// 사용자가 실제로 획득한 아이템 인스턴스다.
///
/// 같은 [itemId]라도 획득 경로에 따라 무제한·기간제·횟수제로 서로 다르게
/// 지급할 수 있다.
class OwnedItem {
  const OwnedItem({
    required this.instanceId,
    required this.itemId,
    this.usageType = ItemUsageType.unlimited,
    this.acquiredAt,
    this.expiresAt,
    this.usesRemaining,
  });

  factory OwnedItem.grant({
    required String itemId,
    String? instanceId,
    ItemUsageType usageType = ItemUsageType.unlimited,
    Duration? duration,
    int? maxUses,
    DateTime? acquiredAt,
  }) {
    final obtainedAt = acquiredAt ?? DateTime.now();
    if (usageType == ItemUsageType.timeLimited && duration == null) {
      throw ArgumentError('기간제 아이템에는 duration이 필요합니다.');
    }
    if (usageType == ItemUsageType.countLimited &&
        (maxUses == null || maxUses <= 0)) {
      throw ArgumentError('횟수제 아이템에는 1 이상의 maxUses가 필요합니다.');
    }
    return OwnedItem(
      instanceId:
          instanceId ?? UlidService.generate(prefix: 'itm', now: obtainedAt),
      itemId: itemId,
      usageType: usageType,
      acquiredAt: obtainedAt,
      expiresAt: duration == null ? null : obtainedAt.add(duration),
      usesRemaining: usageType == ItemUsageType.countLimited ? maxUses : null,
    );
  }

  final String instanceId;
  final String itemId;
  final ItemUsageType usageType;
  final DateTime? acquiredAt;
  final DateTime? expiresAt;
  final int? usesRemaining;

  bool isUsableAt(DateTime now) {
    if (expiresAt != null && !expiresAt!.isAfter(now)) return false;
    if (usesRemaining != null && usesRemaining! <= 0) return false;
    return true;
  }

  OwnedItem consumeUse() {
    if (usageType != ItemUsageType.countLimited ||
        usesRemaining == null ||
        usesRemaining! <= 0) {
      return this;
    }
    return copyWith(usesRemaining: usesRemaining! - 1);
  }

  OwnedItem copyWith({
    int? usesRemaining,
  }) {
    return OwnedItem(
      instanceId: instanceId,
      itemId: itemId,
      usageType: usageType,
      acquiredAt: acquiredAt,
      expiresAt: expiresAt,
      usesRemaining: usesRemaining ?? this.usesRemaining,
    );
  }

  Map<String, dynamic> toJson() => {
        'instanceId': instanceId,
        'itemId': itemId,
        'usageType': usageType.name,
        if (acquiredAt != null) 'acquiredAt': acquiredAt!.toIso8601String(),
        if (expiresAt != null) 'expiresAt': expiresAt!.toIso8601String(),
        if (usesRemaining != null) 'usesRemaining': usesRemaining,
      };

  factory OwnedItem.fromJson(Map<String, dynamic> json) {
    final expiresAt = DateTime.tryParse(json['expiresAt'] as String? ?? '');
    final usesRemaining = (json['usesRemaining'] as num?)?.toInt();
    final savedUsageType = json['usageType'] as String?;

    // usageType이 없던 기존 세이브 데이터는 상태 필드로 사용 형태를 추론한다.
    final usageType = savedUsageType == null
        ? expiresAt != null
            ? ItemUsageType.timeLimited
            : usesRemaining != null
                ? ItemUsageType.countLimited
                : ItemUsageType.unlimited
        : ItemUsageType.values.byName(savedUsageType);

    return OwnedItem(
      instanceId: json['instanceId'] as String,
      itemId: json['itemId'] as String,
      usageType: usageType,
      acquiredAt: DateTime.tryParse(json['acquiredAt'] as String? ?? ''),
      expiresAt: expiresAt,
      usesRemaining: usesRemaining,
    );
  }
}

/// JSON 아이템 정의를 ID로 제공하는 읽기 전용 시스템 카탈로그.
class ItemCatalog {
  const ItemCatalog._();

  static Map<String, ItemDefinition> _definitions = const {};

  static UnmodifiableMapView<String, ItemDefinition> get definitions =>
      UnmodifiableMapView(_definitions);

  static bool get isLoaded => _definitions.isNotEmpty;

  static void load(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final definitions = <String, ItemDefinition>{};

    for (final raw in rawItems.whereType<Map>()) {
      final definition =
          ItemDefinition.fromJson(Map<String, dynamic>.from(raw));
      if (definition.id.isEmpty || definitions.containsKey(definition.id)) {
        throw FormatException(
          'Invalid or duplicate item ID: ${definition.id}',
        );
      }
      if (!ItemAbilityCatalog.definitions
          .containsKey(definition.mainAbilityId)) {
        throw FormatException(
          '${definition.id} references unknown main ability '
          '${definition.mainAbilityId}',
        );
      }
      for (final abilityId in definition.secondaryAbilityIds) {
        if (!ItemAbilityCatalog.definitions.containsKey(abilityId)) {
          throw FormatException(
            '${definition.id} references unknown secondary ability $abilityId',
          );
        }
      }
      definitions[definition.id] = definition;
    }

    if (definitions.isEmpty) {
      throw const FormatException('Item catalog is empty');
    }
    _definitions = Map.unmodifiable(definitions);
  }

  static GameItem create(String id) {
    final definition = _definitions[id];
    if (definition == null) {
      throw ArgumentError.value(id, 'id', 'Unknown item');
    }
    return GameItem.fromDefinition(definition);
  }

  static GameItem? maybeOf(String id) {
    final definition = _definitions[id];
    return definition == null ? null : GameItem.fromDefinition(definition);
  }

  static GameItem of(String id) => create(id);

  static List<GameItem> get all {
    final items = _definitions.keys.map(create).toList(growable: false);
    items.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return List.unmodifiable(items);
  }

  static List<GameItem> get enabledItems =>
      all.where((item) => item.enabled).toList(growable: false);
}

class InitialItemGrant {
  const InitialItemGrant({
    required this.itemId,
    required this.usageType,
    this.instanceId,
    this.durationDays,
    this.maxUses,
  });

  factory InitialItemGrant.fromJson(Map<String, dynamic> json) {
    return InitialItemGrant(
      instanceId: json['instanceId'] as String?,
      itemId: json['itemId'] as String,
      usageType: ItemUsageType.values.byName(json['usageType'] as String),
      durationDays: (json['durationDays'] as num?)?.toInt(),
      maxUses: (json['maxUses'] as num?)?.toInt(),
    );
  }

  final String? instanceId;
  final String itemId;
  final ItemUsageType usageType;
  final int? durationDays;
  final int? maxUses;

  OwnedItem create({DateTime? acquiredAt}) => OwnedItem.grant(
        itemId: itemId,
        instanceId: instanceId,
        usageType: usageType,
        duration: durationDays == null ? null : Duration(days: durationDays!),
        maxUses: maxUses,
        acquiredAt: acquiredAt,
      );
}

/// 신규 사용자의 최초 지급 내역. 아이템 종류 카탈로그와 분리한다.
class InitialInventoryCatalog {
  const InitialInventoryCatalog._();

  static List<InitialItemGrant> _grants = const [];

  static bool get isLoaded => _grants.isNotEmpty;

  static void load(Map<String, dynamic> json) {
    final grants = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((raw) => InitialItemGrant.fromJson(
              Map<String, dynamic>.from(raw),
            ))
        .toList(growable: false);

    final instanceIds = <String>{};
    for (final grant in grants) {
      if (!ItemCatalog.definitions.containsKey(grant.itemId)) {
        throw FormatException(
          'Initial inventory references unknown item ${grant.itemId}',
        );
      }
      if (grant.instanceId != null && !instanceIds.add(grant.instanceId!)) {
        throw FormatException(
          'Duplicate initial inventory instance ID: ${grant.instanceId}',
        );
      }
      // 생성해 보며 기간제·횟수제 필수값을 함께 검증한다.
      grant.create(acquiredAt: DateTime.fromMillisecondsSinceEpoch(0));
    }
    _grants = List.unmodifiable(grants);
  }

  static List<OwnedItem> create({DateTime? acquiredAt}) => _grants
      .map((grant) => grant.create(acquiredAt: acquiredAt))
      .toList(growable: false);
}
