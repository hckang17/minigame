import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/maps/map1/map1_assets_const.dart';
import 'package:mygame/source/maps/map1/map1_pattern.dart';
import 'package:mygame/source/maps/map_common_assets.dart';
import 'package:mygame/source/maps/scrolling_stage_game.dart';
import 'package:mygame/source/player.dart';

class Map1Game extends ScrollingStageGame {
  Map1Game({required super.setting, required super.userData});

  static const String mapCode = 'map1';

  static const MapAssets baseAssets = MapAssets(
    imageAssets: [Map1Assets.backgroundImg],
    audioAssets: [Map1Assets.bgm, Map1Assets.timeoutSfx],
  );

  static MapAssets collectAssets() =>
      baseAssets.merge(Map1PatternController.assets);

  @override
  String get backgroundPath => Map1Assets.backgroundImg;
  @override
  bool get enableBackgroundMotion => true;
  @override
  double get backgroundMotionSpeed => 0.6;
  @override
  double get backgroundMotionAmplitudeFactor => 0.6;

  @override
  String get bgmAssetPath => Map1Assets.bgm;
  @override
  String get timeoutSfxAssetPath => Map1Assets.timeoutSfx;
  @override
  String get crashSfxAssetPath => Map1Assets.crashSfx;
  @override
  String get itemGetSfxAssetPath => Map1Assets.itemGetSfx;

  late final Map1PatternController patternController;

  @override
  Player createPlayer(PlayerSkin skin, AbilityStats equipmentStats) =>
      Map1Player(
        skin: skin,
        baseStats: userData.characterStatsForStage(mapCode),
        equipmentStats: equipmentStats,
      );

  @override
  void initializePattern() {
    patternController = Map1PatternController(this);
  }

  @override
  void updatePattern(double dt) => patternController.update(dt);

  void updatePlayerHpRatio({required int currentHp, required int maxHp}) {
    updatePlayerHp(currentHp: currentHp, maxHp: maxHp);
  }
}

class Map1Player extends StagePlayer<Map1Game> {
  Map1Player({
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

class Map1Enemy extends StageEnemy<Map1Game> {
  static const List<String> audioAssets = [Map1Assets.crashSfx];

  Map1Enemy({
    required super.initialPosition,
    super.attackPower,
    super.spritePath,
    super.hitboxShape = InteractableHitboxShape.circle,
    super.size,
    super.velocity,
  });
}
