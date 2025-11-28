/*
  /// 각 Map파일마다 갖게 될 MetaData
*/

import 'package:mygame/source/maps/map_common_assets.dart';
import 'package:mygame/model/setting.dart';
import 'package:mygame/model/user_data.dart';
import 'package:mygame/source/maps/map_base.dart';

/// 맵 하나에 대한 메타데이터
class MapDefinition {
  final String code;  // "map1"
  final String name;  // "Map 1 - Tutorial"
  final String ruleText; // 로딩 화면에 보여줄 규칙 설명
  final MapAssets assets;

  /// 실제 게임 객체를 만드는 팩토리
  final BaseStageGame Function(Setting setting, UserData userData) createGame;

  const MapDefinition({
    required this.code,
    required this.name,
    required this.ruleText,
    required this.assets,
    required this.createGame,
  });
}