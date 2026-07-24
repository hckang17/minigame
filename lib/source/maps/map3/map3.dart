import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/maps/map3/map3_assets_const.dart';
import 'package:mygame/source/maps/map3/map3_pattern.dart';
import 'package:mygame/source/maps/map_common_assets.dart';
import 'package:mygame/source/maps/scrolling_stage_game.dart';
import 'package:mygame/source/player.dart';
import 'package:mygame/source/score_pickup.dart';

class Map3Game extends ScrollingStageGame {
  Map3Game({required super.setting, required super.userData});

  static const String mapCode = 'map3';

  static const MapAssets baseAssets = MapAssets(
    imageAssets: [Map3Assets.backgroundImg],
    audioAssets: [Map3Assets.bgm, Map3Assets.timeoutSfx],
  );

  static MapAssets collectAssets() =>
      baseAssets.merge(Map3PatternController.assets);

  @override
  String get backgroundPath => Map3Assets.backgroundImg;
  @override
  bool get enableBackgroundMotion => true;
  @override
  double get backgroundMotionSpeed => 1.1;
  @override
  double get backgroundMotionAmplitudeFactor => 0.9;

  @override
  String get bgmAssetPath => Map3Assets.bgm;
  @override
  String get timeoutSfxAssetPath => Map3Assets.timeoutSfx;
  @override
  String get crashSfxAssetPath => Map3Assets.crashSfx;
  @override
  String get itemGetSfxAssetPath => Map3Assets.itemGetSfx;

  late final Map3PatternController patternController;

  @override
  Player createPlayer(PlayerSkin skin, AbilityStats equipmentStats) =>
      Map3Player(
        skin: skin,
        baseStats: userData.characterStatsForStage(mapCode),
        equipmentStats: equipmentStats,
      );

  @override
  void initializePattern() {
    patternController = Map3PatternController(this);
  }

  @override
  void updatePattern(double dt) => patternController.update(dt);
}

class Map3Player extends StagePlayer<Map3Game> {
  Map3Player({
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

class Map3Enemy extends StageEnemy<Map3Game> {
  Map3Enemy({
    required super.initialPosition,
    required super.spritePath,
    super.attackPower = 2,
    super.hitboxShape = InteractableHitboxShape.circle,
    super.size,
    super.velocity,
    this.spinSpeed = 0,
  });

  final double spinSpeed;

  @override
  void update(double dt) {
    super.update(dt);
    angle += spinSpeed * dt;
  }
}

class Map3SugarCream extends ScorePickup<Map3Game> {
  Map3SugarCream({
    required super.initialPosition,
    super.velocity,
  }) : super(
          spritePath: Map3Assets.sugarCreamSkin,
        );
}
