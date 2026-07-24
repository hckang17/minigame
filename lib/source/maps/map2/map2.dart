import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/maps/map2/map2_assets_const.dart';
import 'package:mygame/source/maps/map2/map2_pattern.dart';
import 'package:mygame/source/maps/map_common_assets.dart';
import 'package:mygame/source/maps/scrolling_stage_game.dart';
import 'package:mygame/source/player.dart';

class Map2Game extends ScrollingStageGame {
  Map2Game({required super.setting, required super.userData});

  static const String mapCode = 'map2';

  static const MapAssets baseAssets = MapAssets(
    imageAssets: [Map2Assets.backgroundImg],
    audioAssets: [Map2Assets.bgm, Map2Assets.timeoutSfx],
  );

  static MapAssets collectAssets() =>
      baseAssets.merge(Map2PatternController.assets);

  @override
  String get backgroundPath => Map2Assets.backgroundImg;
  @override
  bool get enableBackgroundMotion => true;
  @override
  double get backgroundMotionSpeed => 0.75;
  @override
  double get backgroundMotionAmplitudeFactor => 0.7;

  @override
  String get bgmAssetPath => Map2Assets.bgm;
  @override
  String get timeoutSfxAssetPath => Map2Assets.timeoutSfx;
  @override
  String get crashSfxAssetPath => Map2Assets.crashSfx;
  @override
  String get itemGetSfxAssetPath => Map2Assets.itemGetSfx;

  late final Map2PatternController patternController;

  @override
  Player createPlayer(PlayerSkin skin, AbilityStats equipmentStats) =>
      Map2Player(
        skin: skin,
        baseStats: userData.characterStatsForStage(mapCode),
        equipmentStats: equipmentStats,
      );

  @override
  void initializePattern() {
    patternController = Map2PatternController(this);
  }

  @override
  void updatePattern(double dt) => patternController.update(dt);
}

class Map2Player extends StagePlayer<Map2Game> {
  Map2Player({
    required PlayerSkin skin,
    required AbilityStats baseStats,
    required AbilityStats equipmentStats,
  }) : super(
          baseStats: baseStats,
          equipmentStats: equipmentStats,
          playerSkin: skin,
        ) {
    enableAutoMove = true;
  }
}

class Map2Enemy extends StageEnemy<Map2Game> {
  static const List<String> audioAssets = [Map2Assets.crashSfx];

  Map2Enemy({
    required super.initialPosition,
    super.attackPower,
    super.spritePath,
    super.hitboxShape = InteractableHitboxShape.circle,
    super.size,
    super.velocity,
  });
}
