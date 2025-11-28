/*
  실제 맵들이 MetaData를 Registry형태로 저장해둠.
*/

import 'package:mygame/source/maps/map_definition.dart';
import 'package:mygame/source/maps/map1/map1.dart';
import 'package:mygame/model/setting.dart';
import 'package:mygame/model/user_data.dart';

class MapRegistry {
  static final Map<String, MapDefinition> _maps = {
    Map1Game.mapCode: MapDefinition(
      code: Map1Game.mapCode,
      name: 'Map 1 - Tutorial',
      ruleText: '''
● 적과 충돌하면 HP가 감소합니다.
● HP가 0이 되면 게임 오버입니다.
● 조이스틱(모바일) / 키보드(웹)으로 플레이어를 이동해 탄막을 피하세요.
● 가능한 오래 생존하여 높은 점수를 노려보세요.
      ''',
      assets: Map1Game.collectAssets(),  // 이미 만들어둔 자산 수집 헬퍼
      createGame: (Setting setting, UserData userData) {
        return Map1Game(setting: setting, userData: userData);
      },
    ),
    // 🔥 나중에 Map2Game, Map3Game 도 여기 추가하면 됨.
  };

  static MapDefinition of(String mapCode) {
    final def = _maps[mapCode];
    if (def == null) {
      throw ArgumentError('Unknown mapCode: $mapCode');
    }
    return def;
  }
}