import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/model/ability/ability.dart';
import 'package:mygame/model/character_catalog.dart';
import 'package:mygame/model/user_data.dart';
import 'package:mygame/services/item_effect_engine.dart';

import 'catalog_test_helper.dart';

void main() {
  setUpAll(loadTestCatalogs);

  group('아이템 사전 팩토리', () {
    test('모든 아이템 정의가 능력 사전의 유효한 키를 참조한다', () {
      for (final definition in ItemCatalog.definitions.values) {
        expect(
          ItemAbilityCatalog.definitions,
          contains(definition.mainAbilityId),
        );
        for (final abilityId in definition.secondaryAbilityIds) {
          expect(ItemAbilityCatalog.definitions, contains(abilityId));
        }
      }
    });

    test('아이템은 새로 생성하고 반복 옵션 원본은 재사용한다', () {
      final first = ItemCatalog.create('wisdom_badge');
      final second = ItemCatalog.create('wisdom_badge');

      expect(identical(first, second), isFalse);
      expect(identical(first.mainAbility, second.mainAbility), isTrue);
      expect(first.mainAbility, isA<PassiveItemAbility>());
      expect(
        ItemCatalog.create('guardian_core').secondaryAbilities.single,
        isA<ConditionalItemAbility>(),
      );
    });
  });

  test('캐릭터와 맵별 기본 능력치를 외부 카탈로그에서 조회한다', () {
    expect(CharacterCatalog.defaultStats.maxHp, 3);
    expect(CharacterCatalog.statProfileOf('map1_player').maxHp, 10);
    expect(CharacterCatalog.statProfileOf('map2_player').moveSpeed, 270);
    expect(CharacterCatalog.defaultSkin.statBonuses.maxHp, 5);
    expect(CharacterCatalog.defaultCharacter.id, 'starter_character');
    expect(
      CharacterCatalog.defaultCharacter.statsForStage('map3').maxHp,
      8,
    );
  });

  group('ItemEffectRuntime', () {
    test('같은 EXP 20% 아이템 3개를 합산해 60%로 적용한다', () {
      final runtime = ItemEffectRuntime([
        const OwnedItem(instanceId: 'wisdom-1', itemId: 'wisdom_badge'),
        const OwnedItem(instanceId: 'wisdom-2', itemId: 'wisdom_badge'),
        const OwnedItem(instanceId: 'wisdom-3', itemId: 'wisdom_badge'),
      ]);

      expect(runtime.passiveAbility.expBonusRate, closeTo(0.60, 0.0001));
      expect(runtime.passiveAbility.expBonus, 60);
      expect(runtime.passiveActivations, hasLength(6));
      expect(
        runtime.passiveActivations.every(
          (activation) => activation.message.startsWith('EXP +'),
        ),
        isTrue,
      );
    });

    test('HP 조건 효과는 정해진 횟수만 발동한다', () {
      final runtime = ItemEffectRuntime([
        const OwnedItem(instanceId: 'guardian', itemId: 'guardian_core'),
        const OwnedItem(instanceId: 'lucky', itemId: 'lucky_charm'),
      ]);

      expect(runtime.onHpChanged(0.25), 2);
      expect(runtime.onHpChanged(0.20), 0);
      expect(
        runtime
            .rewardAbility(elapsedTime: const Duration(seconds: 10), score: 0)
            .expBonusRate,
        closeTo(0.25, 0.0001),
      );
    });

    test('HP 조건 효과는 아이템별 발동 기록과 적용값을 함께 반환한다', () {
      final runtime = ItemEffectRuntime([
        const OwnedItem(instanceId: 'guardian', itemId: 'guardian_core'),
        const OwnedItem(instanceId: 'lucky', itemId: 'lucky_charm'),
      ]);

      final hpResult = runtime.resolveHpChanged(0.25);
      expect(hpResult.heal, 2);
      expect(hpResult.activations, hasLength(2));
      expect(
        hpResult.activations.map((activation) => activation.item.id),
        containsAll(['guardian_core', 'lucky_charm']),
      );
      expect(
        hpResult.activations.map((activation) => activation.message),
        contains('HP 2 회복!'),
      );

      final rewardResult = runtime.resolveRewardEffects(
        elapsedTime: const Duration(seconds: 10),
        score: 0,
      );
      expect(rewardResult.ability.expBonusRate, closeTo(0.25, 0.0001));
      expect(rewardResult.activations, hasLength(1));
      expect(rewardResult.activations.single.item.id, 'lucky_charm');
    });

    test('생존시간과 점수 조건을 보상 시점에 평가한다', () {
      final runtime = ItemEffectRuntime([
        const OwnedItem(instanceId: 'medal', itemId: 'veteran_medal'),
      ]);

      final before = runtime.rewardAbility(
          elapsedTime: const Duration(seconds: 29), score: 14);
      final after = runtime.rewardAbility(
          elapsedTime: const Duration(seconds: 30), score: 15);

      expect(before.expBonusRate, 0);
      expect(before.goldBonusRate, 0);
      expect(after.expBonusRate, closeTo(0.30, 0.0001));
      expect(after.goldBonusRate, closeTo(0.20, 0.0001));

      final result = runtime.resolveRewardEffects(
        elapsedTime: const Duration(seconds: 30),
        score: 15,
      );
      expect(result.activations, hasLength(2));
    });
  });

  group('ItemLoadout', () {
    test('장착 개수를 4개로 제한한다', () {
      const candidate =
          OwnedItem(instanceId: 'candidate', itemId: 'wisdom_badge');
      final result = ItemLoadout.validateEquip(
        candidate: candidate,
        equipped: const [
          OwnedItem(instanceId: 'one', itemId: 'wisdom_badge'),
          OwnedItem(instanceId: 'two', itemId: 'guardian_core'),
          OwnedItem(instanceId: 'three', itemId: 'wind_boots'),
          OwnedItem(instanceId: 'four', itemId: 'veteran_medal'),
        ],
      );

      expect(result.success, isFalse);
    });

    test('같은 배타 그룹의 아이템을 함께 장착하지 못한다', () {
      const candidate = OwnedItem(instanceId: 'rival', itemId: 'rival_charm');
      final result = ItemLoadout.validateEquip(
        candidate: candidate,
        equipped: const [
          OwnedItem(instanceId: 'lucky', itemId: 'lucky_charm'),
        ],
      );

      expect(result.success, isFalse);
      expect(result.message, contains('행운의 부적'));
    });
  });

  test('아이템 인벤토리와 장착 슬롯을 JSON으로 복원한다', () {
    final original = UserData();
    final restored = UserData.fromJson(original.toJson());

    expect(restored.inventory.length, original.inventory.length);
    expect(restored.equipments.itemSlots, original.equipments.itemSlots);
    expect(
      restored.equipments.characterInstanceId,
      original.equipments.characterInstanceId,
    );
    expect(
      restored.equipments.skinInstanceId,
      original.equipments.skinInstanceId,
    );
    expect(restored.equippedItems.length, 2);
  });

  test('아이템 사용 조건은 카탈로그가 아니라 보유 인스턴스에 저장한다', () {
    final definition = ItemCatalog.of('emergency_kit');
    final limited = OwnedItem.grant(
      instanceId: 'limited-kit',
      itemId: definition.id,
      usageType: ItemUsageType.countLimited,
      maxUses: 5,
    );
    const unlimited = OwnedItem(
      instanceId: 'unlimited-kit',
      itemId: 'emergency_kit',
    );

    expect(definition.description, isNotEmpty);
    expect(limited.usesRemaining, 5);
    expect(unlimited.usageType, ItemUsageType.unlimited);
  });

  test('기존 저장 데이터의 기간과 횟수 필드로 사용 형태를 마이그레이션한다', () {
    final restored = OwnedItem.fromJson({
      'instanceId': 'legacy-kit',
      'itemId': 'emergency_kit',
      'usesRemaining': 3,
    });

    expect(restored.usageType, ItemUsageType.countLimited);
    expect(restored.usesRemaining, 3);
    expect(restored.toJson()['usageType'], 'countLimited');
  });
}
