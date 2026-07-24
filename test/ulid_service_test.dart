import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/model/owned_asset.dart';
import 'package:mygame/model/user_data.dart';
import 'package:mygame/services/ulid_service.dart';

import 'catalog_test_helper.dart';

void main() {
  setUpAll(loadTestCatalogs);

  test('ULID는 접두어별 형식과 같은 밀리초 단조 증가를 보장한다', () {
    final now = DateTime.utc(2026, 7, 24, 10);
    final first = UlidService.generate(prefix: 'itm', now: now);
    final second = UlidService.generate(prefix: 'itm', now: now);

    expect(UlidService.isValid(first, prefix: 'itm'), isTrue);
    expect(UlidService.isValid(second, prefix: 'itm'), isTrue);
    expect(second.compareTo(first), greaterThan(0));
  });

  test('아이템·캐릭터·스킨 지급은 서로 다른 ULID 인스턴스를 만든다', () {
    final firstItem = OwnedItem.grant(itemId: 'wisdom_badge');
    final secondItem = OwnedItem.grant(itemId: 'wisdom_badge');
    final character = OwnedCharacter.grant(characterId: 'starter_character');
    final skin = OwnedSkin.grant(skinId: 'default');

    expect(UlidService.isValid(firstItem.instanceId, prefix: 'itm'), isTrue);
    expect(UlidService.isValid(secondItem.instanceId, prefix: 'itm'), isTrue);
    expect(firstItem.instanceId, isNot(secondItem.instanceId));
    expect(
      UlidService.isValid(character.instanceId, prefix: 'chr'),
      isTrue,
    );
    expect(UlidService.isValid(skin.instanceId, prefix: 'skn'), isTrue);
  });

  test('신규 사용자 장착 상태는 보유 인스턴스 ULID를 참조한다', () {
    final user = UserData();

    expect(
      user.inventory.every(
        (owned) => UlidService.isValid(owned.instanceId, prefix: 'itm'),
      ),
      isTrue,
    );
    expect(
      user.characters.every(
        (owned) => UlidService.isValid(owned.instanceId, prefix: 'chr'),
      ),
      isTrue,
    );
    expect(
      user.skins.every(
        (owned) => UlidService.isValid(owned.instanceId, prefix: 'skn'),
      ),
      isTrue,
    );
    expect(
      user.characters.any(
          (owned) => owned.instanceId == user.equipments.characterInstanceId),
      isTrue,
    );
    expect(
      user.skins
          .any((owned) => owned.instanceId == user.equipments.skinInstanceId),
      isTrue,
    );
    for (final itemId in user.equipments.itemSlots.whereType<String>()) {
      expect(
        user.inventory.any((owned) => owned.instanceId == itemId),
        isTrue,
      );
    }
  });

  test('이전 playerSkinId 저장 형식을 스킨 인스턴스 ULID로 마이그레이션한다', () {
    final restored = UserData.fromJson({
      'nickname': 'Legacy',
      'equipments': {
        'playerSkinId': 'test_skin',
        'itemSlots': <String?>[],
      },
    });

    expect(restored.equippedPlayerSkin.id, 'test_skin');
    expect(restored.equippedCharacter.characterId, 'starter_character');
    expect(
      UlidService.isValid(
        restored.equipments.skinInstanceId,
        prefix: 'skn',
      ),
      isTrue,
    );
    expect(restored.toJson()['saveVersion'], 3);
  });

  test('이전 아이템 인스턴스 ID를 ULID로 바꾸고 장착 참조도 보존한다', () {
    final restored = UserData.fromJson({
      'inventory': [
        {
          'instanceId': 'owned_wisdom',
          'itemId': 'wisdom_badge',
        },
      ],
      'equipments': {
        'playerSkinId': 'default',
        'itemSlots': ['owned_wisdom', null, null, null],
      },
    });

    final migratedId = restored.inventory.single.instanceId;
    expect(UlidService.isValid(migratedId, prefix: 'itm'), isTrue);
    expect(restored.equipments.itemSlots.first, migratedId);
  });
}
