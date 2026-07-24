import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/item_effect_activation.dart';
import 'package:mygame/model/setting.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/model/user_data.dart';
import 'package:mygame/presenter/widget/game_text_effect.dart';
import 'package:mygame/services/item_effect_engine.dart';
import 'package:mygame/source/enemy.dart';
import 'package:mygame/source/maps/map_base.dart';
import 'package:mygame/source/player.dart';
import 'package:mygame/source/player_controller.dart';

/// 종스크롤 스테이지가 공유하는 실행 상태, 입력, 오디오, 종료 처리.
abstract class ScrollingStageGame extends BaseStageGame
    with
        HasCollisionDetection,
        HasKeyboardHandlerComponents,
        PanDetector,
        MouseMovementDetector {
  ScrollingStageGame({
    required this.setting,
    required this.userData,
  });

  final Setting setting;
  final UserData userData;

  String get bgmAssetPath;
  String get timeoutSfxAssetPath;
  String get crashSfxAssetPath;
  String get itemGetSfxAssetPath;

  late final double bgmVolume;
  late final double sfxVolume;
  late final Player player;
  late final ItemEffectRuntime itemEffectRuntime;
  @override
  late final AbilityStats playerAbility;
  late final PlayerInputController playerInputController;

  AudioPool? _enemyCrashPool;
  AudioPool? _itemGetPool;
  AudioPool get enemyCrashPool => _enemyCrashPool!;
  AudioPool get itemGetPool => _itemGetPool!;

  bool isGameOver = false;
  final StreamController<ItemEffectActivation> _itemEffectController =
      StreamController<ItemEffectActivation>.broadcast(sync: true);
  RewardEffectResolution? _rewardResolution;

  @override
  Stream<ItemEffectActivation> get itemEffectActivations =>
      _itemEffectController.stream;

  @override
  List<ItemEffectActivation> get resultItemEffectActivations =>
      _rewardResolution?.activations ?? const [];

  @override
  final ValueNotifier<Duration> elapsedTime = ValueNotifier(Duration.zero);
  @override
  final ValueNotifier<int> score = ValueNotifier(0);
  @override
  final ValueNotifier<double> playerHpRatio = ValueNotifier(1);
  @override
  final ValueNotifier<int> playerCurrentHp = ValueNotifier(0);
  @override
  final ValueNotifier<int> playerMaxHp = ValueNotifier(0);
  @override
  final ValueNotifier<bool> isGameOverNotifier = ValueNotifier(false);
  @override
  final ValueNotifier<int> bonusGold = ValueNotifier(0);
  @override
  final ValueNotifier<int> bonusExp = ValueNotifier(0);

  Player createPlayer(PlayerSkin skin, AbilityStats equipmentStats);
  void initializePattern();
  void updatePattern(double dt);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    debugMode = setting.isDebugMode;
    bgmVolume = setting.bgmVolume;
    sfxVolume = setting.sfxVolume;

    await FlameAudio.bgm.stop();
    await FlameAudio.bgm.play(bgmAssetPath, volume: bgmVolume);

    _enemyCrashPool = await FlameAudio.createPool(
      crashSfxAssetPath,
      maxPlayers: 5,
    );
    _itemGetPool = await FlameAudio.createPool(
      itemGetSfxAssetPath,
      maxPlayers: 10,
    );

    itemEffectRuntime = ItemEffectRuntime(userData.equippedItems);
    player = createPlayer(
      userData.equippedPlayerSkin,
      itemEffectRuntime.passiveAbility,
    )..position = Vector2(size.x / 2, size.y - 80);
    add(player);

    playerAbility = player.stats;
    bonusGold.value = playerAbility.goldBonus;
    bonusExp.value = playerAbility.expBonus;
    updatePlayerHp(
      currentHp: player.currentHp,
      maxHp: player.maxHp,
    );

    playerInputController = PlayerInputController(game: this, player: player);
    initializePattern();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isGameOver || !isStageStarted) return;

    elapsedTime.value += Duration(microseconds: (dt * 1e6).toInt());
    updatePattern(dt);
  }

  void addScore(int delta) {
    score.value += delta;
  }

  void updatePlayerHp({
    required int currentHp,
    required int maxHp,
  }) {
    playerCurrentHp.value = currentHp;
    playerMaxHp.value = maxHp;
    playerHpRatio.value = maxHp <= 0 ? 0 : (currentHp / maxHp).clamp(0.0, 1.0);
  }

  void resolvePlayerHpAfterDamage(Player damagedPlayer) {
    final ratio = damagedPlayer.maxHp <= 0
        ? 0.0
        : damagedPlayer.currentHp / damagedPlayer.maxHp;
    final resolution = itemEffectRuntime.resolveHpChanged(ratio);
    if (resolution.heal > 0) damagedPlayer.restoreHp(resolution.heal);
    for (final activation in resolution.activations) {
      _itemEffectController.add(activation);
    }
    updatePlayerHp(
      currentHp: damagedPlayer.currentHp,
      maxHp: damagedPlayer.maxHp,
    );
  }

  @override
  AbilityStats get rewardAbility {
    final resolution = _rewardResolution ??
        itemEffectRuntime.resolveRewardEffects(
          elapsedTime: elapsedTime.value,
          score: score.value,
        );
    return playerAbility.add(resolution.ability);
  }

  void onPlayerDead() {
    if (isGameOver) return;

    isGameOver = true;
    _rewardResolution = itemEffectRuntime.resolveRewardEffects(
      elapsedTime: elapsedTime.value,
      score: score.value,
    );
    isGameOverNotifier.value = true;
    player.removeFromParent();
    FlameAudio.bgm.stop();
    FlameAudio.play(timeoutSfxAssetPath, volume: sfxVolume);
  }

  bool isOutsideStage(
    PositionComponent component, {
    double sideMargin = 40,
    double topMargin = 300,
  }) {
    return component.position.y - component.size.y / 2 > size.y + sideMargin ||
        component.position.y + component.size.y / 2 < -topMargin ||
        component.position.x - component.size.x / 2 > size.x + sideMargin ||
        component.position.x + component.size.x / 2 < -sideMargin;
  }

  @override
  void onMouseMove(PointerHoverInfo info) {
    playerInputController.handleMouseMove(info);
  }

  @override
  void onPanStart(DragStartInfo info) {
    playerInputController.handlePanStart(info);
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    playerInputController.handlePanUpdate(info);
  }

  @override
  void onPanEnd(DragEndInfo info) {
    playerInputController.handlePanEnd();
  }

  @override
  void onPanCancel() {
    playerInputController.handlePanEnd();
  }

  @override
  void onRemove() {
    _itemEffectController.close();
    _enemyCrashPool?.dispose();
    _itemGetPool?.dispose();
    super.onRemove();
  }
}

abstract class StagePlayer<G extends ScrollingStageGame> extends Player
    with HasGameRef<G> {
  StagePlayer({
    required super.baseStats,
    required super.equipmentStats,
    required super.playerSkin,
  });

  @override
  void update(double dt) {
    super.update(dt);
    final halfWidth = size.x / 2;
    final halfHeight = size.y / 2;
    position.x = position.x.clamp(halfWidth, gameRef.size.x - halfWidth);
    position.y = position.y.clamp(halfHeight, gameRef.size.y - halfHeight);
  }

  @override
  void onDamageHit(int damage) {
    currentHp -= damage;
    if (currentHp < 0) currentHp = 0;
    gameRef.resolvePlayerHpAfterDamage(this);
    if (currentHp <= 0) onDeath();
  }

  @override
  void onDeath() {
    gameRef.onPlayerDead();
  }
}

abstract class StageEnemy<G extends ScrollingStageGame> extends Enemy
    with HasGameRef<G> {
  StageEnemy({
    required Vector2 initialPosition,
    super.attackPower,
    super.spritePath,
    super.hitboxShape,
    super.size,
    super.velocity,
  }) : super(position: initialPosition);

  @override
  void update(double dt) {
    super.update(dt);
    if (gameRef.isOutsideStage(this)) {
      removeFromParent();
    }
  }

  @override
  void onHitPlayerCore({
    required Player player,
    required Set<Vector2> intersectionPoints,
    required ShapeHitbox playerHitbox,
  }) {
    player.onDamageHit(attackPower);
    gameRef.enemyCrashPool.start(volume: gameRef.sfxVolume);

    final hitPosition = intersectionPoints.isNotEmpty
        ? intersectionPoints.first
        : player.position.clone();
    gameRef.add(
      DamageText(
        position: hitPosition + Vector2(0, -50),
        text: 'HP - $attackPower',
      ),
    );
    removeFromParent();
  }
}
