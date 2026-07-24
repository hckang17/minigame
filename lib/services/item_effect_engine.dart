import 'package:mygame/model/ability/ability.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/model/item_effect_activation.dart';

class ItemEquipResult {
  const ItemEquipResult._(this.success, this.message);

  const ItemEquipResult.success([String message = '아이템을 장착했습니다.'])
      : this._(true, message);

  const ItemEquipResult.failure(String message) : this._(false, message);

  final bool success;
  final String message;
}

class ItemLoadout {
  const ItemLoadout._();

  static ItemEquipResult validateEquip({
    required OwnedItem candidate,
    required List<OwnedItem> equipped,
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();
    if (!candidate.isUsableAt(currentTime)) {
      return const ItemEquipResult.failure('사용기간 또는 남은 횟수가 만료된 아이템입니다.');
    }
    if (equipped.any((item) => item.instanceId == candidate.instanceId)) {
      return const ItemEquipResult.failure('이미 장착 중인 아이템입니다.');
    }
    if (equipped.length >= 4) {
      return const ItemEquipResult.failure('아이템은 최대 4개까지 장착할 수 있습니다.');
    }

    final definition = ItemCatalog.of(candidate.itemId);
    for (final current in equipped) {
      final currentDefinition = ItemCatalog.of(current.itemId);
      final isDirectConflict =
          definition.conflictingItemIds.contains(currentDefinition.id) ||
              currentDefinition.conflictingItemIds.contains(definition.id);
      final isGroupConflict = definition.exclusiveGroup != null &&
          definition.exclusiveGroup == currentDefinition.exclusiveGroup;
      if (isDirectConflict || isGroupConflict) {
        return ItemEquipResult.failure(
          '${currentDefinition.name} 아이템과 함께 장착할 수 없습니다.',
        );
      }
    }
    return const ItemEquipResult.success();
  }
}

/// 장착 아이템의 패시브 합산과 조건부 발동 상태를 한 게임 동안 관리한다.
class ItemEffectRuntime {
  ItemEffectRuntime(List<OwnedItem> equippedItems)
      : _equippedItems = List.unmodifiable(equippedItems);

  final List<OwnedItem> _equippedItems;
  final Map<String, int> _activationCounts = {};
  final List<_ActivatedRewardEffect> _activatedRewardEffects = [];

  Iterable<({OwnedItem owned, GameItem item})> get _usableItems sync* {
    final now = DateTime.now();
    for (final owned in _equippedItems) {
      final item = ItemCatalog.maybeOf(owned.itemId);
      if (item != null && owned.isUsableAt(now)) {
        yield (owned: owned, item: item);
      }
    }
  }

  AbilityStats get passiveAbility {
    var result = AbilityStats.zero;
    for (final entry in _usableItems) {
      for (final ability in entry.item.abilities.where((a) => a.isPassive)) {
        result = _addAbility(result, ability);
      }
    }
    return result;
  }

  List<ItemEffectActivation> get passiveActivations => List.unmodifiable([
        for (final entry in _usableItems)
          for (final ability in entry.item.abilities.where((a) => a.isPassive))
            ItemEffectActivation(
              ownedItem: entry.owned,
              item: entry.item,
              ability: ability,
              phase: ItemEffectPhase.passive,
              message: ability.description,
            ),
      ]);

  /// HP 변화 직후 호출한다. 발동한 회복 효과의 총량을 반환한다.
  int onHpChanged(double hpRatio) => resolveHpChanged(hpRatio).heal;

  /// HP 변화로 발동한 효과의 적용값과 개별 발동 기록을 함께 반환한다.
  HpEffectResolution resolveHpChanged(double hpRatio) {
    var heal = 0;
    final activations = <ItemEffectActivation>[];
    for (final entry in _usableItems) {
      for (var index = 0; index < entry.item.abilities.length; index++) {
        final ability = entry.item.abilities[index];
        if (ability.trigger.type != ItemTriggerType.hpBelow ||
            hpRatio > ability.trigger.threshold) {
          continue;
        }
        final key = '${entry.owned.instanceId}:$index';
        if (!_canActivate(key, ability.trigger.maxActivations)) continue;
        _activationCounts[key] = (_activationCounts[key] ?? 0) + 1;

        if (ability.stat == ItemStat.heal) {
          heal += ability.value.round();
        } else if (ability.isRewardStat) {
          _activatedRewardEffects.add(
            _ActivatedRewardEffect(
              key: key,
              ownedItem: entry.owned,
              item: entry.item,
              ability: ability,
            ),
          );
        }
        activations.add(
          ItemEffectActivation(
            ownedItem: entry.owned,
            item: entry.item,
            ability: ability,
            phase: ItemEffectPhase.inGame,
            message: ability.stat == ItemStat.heal
                ? 'HP ${ability.value.round()} 회복!'
                : '${ability.description} 활성화!',
          ),
        );
      }
    }
    return HpEffectResolution(
      heal: heal,
      activations: List.unmodifiable(activations),
    );
  }

  AbilityStats rewardAbility({
    required Duration elapsedTime,
    required int score,
  }) =>
      resolveRewardEffects(elapsedTime: elapsedTime, score: score).ability;

  RewardEffectResolution resolveRewardEffects({
    required Duration elapsedTime,
    required int score,
  }) {
    var result = AbilityStats.zero;
    final appliedKeys = <String>{};
    final activations = <ItemEffectActivation>[];

    for (final activated in _activatedRewardEffects) {
      if (appliedKeys.add(activated.key)) {
        result = _addAbility(result, activated.ability);
        activations.add(
          ItemEffectActivation(
            ownedItem: activated.ownedItem,
            item: activated.item,
            ability: activated.ability,
            phase: ItemEffectPhase.result,
            message: '${activated.ability.description} 보너스 적용!',
          ),
        );
      }
    }

    for (final entry in _usableItems) {
      for (var index = 0; index < entry.item.abilities.length; index++) {
        final ability = entry.item.abilities[index];
        if (!ability.isRewardStat || ability.isPassive) continue;
        final trigger = ability.trigger;
        final conditionMet = switch (trigger.type) {
          ItemTriggerType.survivalTimeAtLeast =>
            elapsedTime.inMilliseconds / 1000 >= trigger.threshold,
          ItemTriggerType.scoreAtLeast => score >= trigger.threshold,
          ItemTriggerType.hpBelow || ItemTriggerType.always => false,
        };
        final key = '${entry.owned.instanceId}:$index';
        if (conditionMet && appliedKeys.add(key)) {
          result = _addAbility(result, ability);
          activations.add(
            ItemEffectActivation(
              ownedItem: entry.owned,
              item: entry.item,
              ability: ability,
              phase: ItemEffectPhase.result,
              message: '${ability.description} 보너스 적용!',
            ),
          );
        }
      }
    }
    return RewardEffectResolution(
      ability: result,
      activations: List.unmodifiable(activations),
    );
  }

  bool _canActivate(String key, int? maxActivations) {
    return maxActivations == null ||
        (_activationCounts[key] ?? 0) < maxActivations;
  }

  static AbilityStats _addAbility(
    AbilityStats current,
    ItemAbility ability,
  ) {
    return switch (ability.stat) {
      ItemStat.maxHp => current.addValues(maxHp: ability.value.round()),
      ItemStat.moveSpeed => current.addValues(moveSpeed: ability.value),
      ItemStat.goldFlat => current.addValues(goldBonus: ability.value.round()),
      ItemStat.expFlat => current.addValues(expBonus: ability.value.round()),
      ItemStat.goldRate => current.addValues(goldBonusRate: ability.value),
      ItemStat.expRate => current.addValues(expBonusRate: ability.value),
      ItemStat.heal => current,
    };
  }
}

class _ActivatedRewardEffect {
  const _ActivatedRewardEffect({
    required this.key,
    required this.ownedItem,
    required this.item,
    required this.ability,
  });

  final String key;
  final OwnedItem ownedItem;
  final GameItem item;
  final ItemAbility ability;
}
