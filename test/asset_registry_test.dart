import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/source/maps/map_common_assets.dart';
import 'package:mygame/source/maps/map_register.dart';

import 'catalog_test_helper.dart';

void main() {
  setUpAll(loadTestCatalogs);

  test('등록된 모든 맵 및 공통 에셋 파일이 존재한다', () {
    final assets = MapAssets.combine([
      GameCommonAssets.assets,
      for (final map in MapRegistry.all) map.assets,
    ]);

    for (final path in assets.imageAssets) {
      expect(
        File('assets/images/$path').existsSync(),
        isTrue,
        reason: '이미지 에셋 누락: assets/images/$path',
      );
    }

    for (final path in assets.audioAssets) {
      expect(
        File('assets/audio/$path').existsSync(),
        isTrue,
        reason: '오디오 에셋 누락: assets/audio/$path',
      );
    }
  });

  test('맵 코드는 중복되지 않고 Map3는 독립 게임을 생성한다', () {
    final maps = MapRegistry.all;
    expect(maps.map((map) => map.code).toSet().length, maps.length);
    expect(MapRegistry.of('map3').code, 'map3');
  });

  test('모든 아이템 이미지와 해상도별 변형 파일이 존재한다', () {
    for (final item in ItemCatalog.all) {
      final base = File(item.iconAssetPath);
      expect(
        base.existsSync(),
        isTrue,
        reason: '아이템 이미지 누락: ${item.iconAssetPath}',
      );

      final directory = base.parent.path;
      final filename = base.uri.pathSegments.last;
      for (final scaleDirectory in ['2.0x', '3.0x']) {
        final variant = File('$directory/$scaleDirectory/$filename');
        expect(
          variant.existsSync(),
          isTrue,
          reason: '아이템 이미지 변형 누락: ${variant.path}',
        );
      }
    }
  });

  test('item rarity frames and resolution variants exist', () {
    for (final rarity in ItemRarity.values) {
      final base = File(rarity.frameAssetPath);
      expect(
        base.existsSync(),
        isTrue,
        reason: 'Missing item rarity frame: ${rarity.frameAssetPath}',
      );

      final directory = base.parent.path;
      final filename = base.uri.pathSegments.last;
      for (final scaleDirectory in ['2.0x', '3.0x']) {
        final variant = File('$directory/$scaleDirectory/$filename');
        expect(
          variant.existsSync(),
          isTrue,
          reason: 'Missing item rarity frame variant: ${variant.path}',
        );
      }
    }
  });

  test('재화 아이콘과 해상도별 변형 파일이 존재한다', () {
    const currencyIcons = [
      'gold_coin.png',
      'gold_coin_bundle.png',
      'gold_banknotes.png',
      'gold_pouch.png',
      'exp_star.png',
      'diamond_single.png',
      'diamond_cluster.png',
      'diamond_pouch.png',
    ];

    for (final filename in currencyIcons) {
      for (final scaleDirectory in ['', '2.0x', '3.0x']) {
        final path = [
          'assets/images/currency',
          if (scaleDirectory.isNotEmpty) scaleDirectory,
          filename,
        ].join('/');
        expect(
          File(path).existsSync(),
          isTrue,
          reason: '재화 이미지 누락: $path',
        );
      }
    }
  });
}
