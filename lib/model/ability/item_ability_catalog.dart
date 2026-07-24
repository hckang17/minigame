import 'dart:collection';

import 'package:mygame/model/ability/conditional_item_ability.dart';
import 'package:mygame/model/ability/item_ability.dart';
import 'package:mygame/model/ability/item_stat.dart';
import 'package:mygame/model/ability/item_trigger.dart';
import 'package:mygame/model/ability/passive_item_ability.dart';

/// JSON에서 읽은 반복 옵션을 ID로 제공하는 읽기 전용 카탈로그.
class ItemAbilityCatalog {
  const ItemAbilityCatalog._();

  static Map<String, ItemAbility> _definitions = const {};

  static UnmodifiableMapView<String, ItemAbility> get definitions =>
      UnmodifiableMapView(_definitions);

  static bool get isLoaded => _definitions.isNotEmpty;

  static void load(Map<String, dynamic> json) {
    final rawAbilities = json['abilities'] as List<dynamic>? ?? const [];
    final definitions = <String, ItemAbility>{};

    for (final raw in rawAbilities.whereType<Map>()) {
      final data = Map<String, dynamic>.from(raw);
      final id = data['id'] as String? ?? '';
      if (id.isEmpty || definitions.containsKey(id)) {
        throw FormatException('Invalid or duplicate item ability ID: $id');
      }

      final trigger = ItemTrigger.fromJson(
        (data['trigger'] as Map?)?.cast<String, dynamic>(),
      );
      final common = (
        id: id,
        name: data['name'] as String? ?? id,
        description: data['description'] as String? ?? '',
        stat: ItemStat.values.byName(data['stat'] as String),
        value: (data['value'] as num).toDouble(),
        stackRule: ItemStackRule.values.byName(
          data['stackRule'] as String? ?? ItemStackRule.add.name,
        ),
      );

      definitions[id] = trigger.type == ItemTriggerType.always
          ? PassiveItemAbility(
              id: common.id,
              name: common.name,
              catalogDescription: common.description,
              stat: common.stat,
              value: common.value,
              stackRule: common.stackRule,
            )
          : ConditionalItemAbility(
              id: common.id,
              name: common.name,
              catalogDescription: common.description,
              stat: common.stat,
              value: common.value,
              stackRule: common.stackRule,
              condition: trigger,
            );
    }

    if (definitions.isEmpty) {
      throw const FormatException('Item ability catalog is empty');
    }
    _definitions = Map.unmodifiable(definitions);
  }

  static ItemAbility of(String id) {
    final ability = _definitions[id];
    if (ability == null) {
      throw ArgumentError.value(id, 'id', 'Unknown item ability');
    }
    return ability;
  }
}
