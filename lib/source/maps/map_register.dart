/*
  실제 맵들이 MetaData를 Registry형태로 저장해둠.
*/

import 'package:mygame/source/maps/map2/map2.dart';
import 'package:mygame/source/maps/map3/map3.dart';
import 'package:mygame/source/maps/map_definition.dart';
import 'package:mygame/source/maps/map1/map1.dart';

class MapRegistry {
  static final Map<String, MapDefinition> _maps = {
    "map1": MapDefinition(
      code: "map1",
      name: "슈가크림(E)",
      ruleText: '''
[Easy Mode]
떨어지는 쿠키와 사탕을 피해서 최대한 많은 슈가크림을 모아야 해요!
아참, 쿠키는 먹으면 많이 아플 수도 있어요.
''',
      assets: Map1Game.collectAssets(),
      createGame: (setting, userData) =>
          Map1Game(setting: setting, userData: userData),
      mapThumbnailPath: null,
      mapAbstraction: "기본 낙하 패턴을 익히는 쉬운 난이도",
    ),
    "map2": MapDefinition(
      code: "map2",
      name: "슈가크림(N)",
      ruleText: '''
[Normal Mode]
떨어지는 쿠키와 사탕을 피해서 최대한 많은 슈가크림을 모아야 해요!
아참, 쿠키는 먹으면 많이 아플 수도 있어요.
''',
      assets: Map2Game.collectAssets(),
      createGame: (setting, userData) =>
          Map2Game(setting: setting, userData: userData),
      mapThumbnailPath: null,
      mapAbstraction: "웨이브와 교차 낙하 패턴이 등장하는 보통 난이도",
    ),
    "map3": MapDefinition(
      code: "map3",
      name: "슈가크림(H)",
      ruleText: '''
[Hard Mode]
떨어지는 쿠키와 사탕을 피해서 최대한 많은 슈가크림을 모아야 해요!
아참, 하드모드에서는 빨간사탕을 먹게 되면 즉시 게임이 끝나요!!
''',
      assets: Map3Game.collectAssets(),
      createGame: (setting, userData) =>
          Map3Game(setting: setting, userData: userData),
      mapThumbnailPath: null,
      mapAbstraction: "빠르고 복합적인 탄막이 이어지는 어려운 난이도",
    ),
  };

  static MapDefinition of(String mapCode) {
    final def = _maps[mapCode];
    if (def == null) {
      throw ArgumentError('Unknown mapCode: $mapCode');
    }
    return def;
  }

  static List<MapDefinition> get all => List.unmodifiable(_maps.values);
}
