import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/source/maps/map_common_assets.dart';
import 'package:mygame/source/maps/map_register.dart';

void main() {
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
}
