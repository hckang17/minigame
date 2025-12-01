// lib/game/maps/map1.dart
import 'dart:ui' as ui;
import 'package:flame/collisions.dart';
import 'package:flame/text.dart';  // Flame의 TextStyle
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mygame/model/character_ability.dart';
import 'package:mygame/model/setting.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/model/user_data.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/maps/map1/map1_assets_const.dart';
import 'package:mygame/source/maps/map_common_assets.dart';
import 'package:mygame/source/maps/map_base.dart';
import 'package:mygame/source/player_controller.dart';
import 'package:mygame/source/player_hitbox.dart';
import 'package:mygame/presenter/widget/game_text_effect.dart';
import '../../player.dart';
import '../../enemy.dart';
import 'package:flame_audio/flame_audio.dart';
import 'map1_pattern.dart';
import 'package:flutter/foundation.dart';

class Map1Game extends BaseStageGame
    with HasCollisionDetection, HasKeyboardHandlerComponents, HasGameRef, PanDetector, MouseMovementDetector {
  Map1Game({
    required this.setting,
    required this.userData,
  });

  /// 🔹 이 맵이 "직접" 사용하는 기본 assets (BGM, 게임오버 효과음 등)
  static const MapAssets baseAssets = MapAssets(
    imageAssets: [
      // Map1이 직접 로드하는 배경/오브젝트 이미지가 있다면 여기 추가
      Map1Assets.backgroundImg,
    ],
    audioAssets: [
      Map1Assets.bgm,
      Map1Assets.timeoutSfx,
    ],
  );

  /// 🔹 Map1 전체에서 필요한 모든 assets (패턴/Enemy 포함)
  static MapAssets collectAssets() {
    // baseAssets + 패턴컨트롤러에서 쓰는 enemy assets
    return baseAssets.merge(Map1PatternController.assets);
  }

  // 🔹 Map1 전용 배경 이미지 경로
  @override
  String? get backgroundPath => Map1Assets.backgroundImg;
  // 실제 경로에 맞게 수정해줘.
  // 예: 'backgrounds/map1_bg.png' or 'map1/map1_bg.png' 등

  // 🔹 Map1에서는 배경이 살짝 좌우로 흔들리게
  @override
  bool get enableBackgroundMotion => true;

  // 속도 (0.5 ~ 1.0 정도가 무난)
  @override
  double get backgroundMotionSpeed => 0.6;

  // 잘리지 않는 최대 범위 중 몇 %까지 쓸지 (0.0~1.0)
  // 너무 크면 왔다갔다가 조금 과해보일 수 있으니 0.5 정도도 괜찮음
  @override
  double get backgroundMotionAmplitudeFactor => 0.6;


  final Setting setting;
  final UserData userData;
  static const String mapCode = "map1";

  // ───────── Map1 Setting변수 
  late double bgmVolume;    // bgm 볼륨
  late double sfxVolume;    // 효과음 볼륨
  bool isGameOver = false;  // 게임이 진행중인지 아닌지 체크하는 변수

  /// 플레이어
  late Map1Player player;
  @override
  late final PlayerAbility playerAbility;               /// Player의 능력
  late PlayerInputController playerInputController;     /// 🔥 Player 조작 전용 컨트롤러

  /// Map1에서 읽어드릴 패턴 컨트롤러로
  late Map1PatternController patternController;

  /// 👇 게임 전체에서 공유할 공식 타이머 & 점수
  @override
  final ValueNotifier<Duration> elapsedTime = ValueNotifier(Duration.zero);
  @override
  final ValueNotifier<int> score = ValueNotifier(0);

  /// 플레이어 HP 비율 (0.0 ~ 1.0)
  @override
  final ValueNotifier<double> playerHpRatio = ValueNotifier(1.0);

  /// 🔥 HP 숫자 노출용
  @override
  final ValueNotifier<int> playerCurrentHp = ValueNotifier(0);
  @override
  final ValueNotifier<int> playerMaxHp = ValueNotifier(0);

  /// Flutter 쪽에서 구독할 GameOver 상태
  @override
  final ValueNotifier<bool> isGameOverNotifier = ValueNotifier(false);

  @override
  // TODO: implement bonusExp
  ValueNotifier<int> get bonusExp => ValueNotifier(0);
  
  @override
  // TODO: implement bonusGold
  ValueNotifier<int> get bonusGold => ValueNotifier(0);

  /// Map1에서 사용할 sfx소스 (과부하 방지)
  late AudioPool enemyCrashPool;
  late AudioPool itemGetPool;

  /// 🚩 Map1이 로딩될 때 진행되는 것
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    bgmVolume = setting.bgmVolume;
    sfxVolume = setting.sfxVolume;

    FlameAudio.bgm.stop();
    await FlameAudio.bgm.play(Map1Assets.bgm, volume: bgmVolume);

    // 🔥 여기서 SFX 풀을 "한 번만" 만든다
    enemyCrashPool = await FlameAudio.createPool(
      Map1Assets.crashSfx,
      maxPlayers: 5,
    );

    itemGetPool = await FlameAudio.createPool(
      Map1Assets.itemGetSfx,
      maxPlayers: 10,
    );

    // 현재 유저가 장착하고 있는 playerSkin을 읽어온다.
    final equippedSkin = userData.equipments.playerSkin;

    // 플레이어 생성
    player = Map1Player(
      skin: equippedSkin,
    )
      ..position = Vector2(size.x / 2, size.y - 80);
    add(player);

    // 플레이어 능력치는 맵에도 저장
    playerAbility = player.ability;

    updatePlayerHpRatio(
      currentHp: player.currentHp,
      maxHp: player.maxHp,
    );

    // 🔥 여기서 PlayerInputController 생성
    playerInputController = PlayerInputController(
      game: this,
      player: player,
    );

    // 패턴 컨트롤러 생성
    patternController = Map1PatternController(this);

    // 초기 HP 비율 세팅
    playerHpRatio.value = 1.0;    
  }
  

  @override
  void update(double dt) {
    super.update(dt);

    if (!isGameOver && isStageStarted) {
      // ⏱ 공식 타이머 업데이트 (UI와 게임 로직에서 같이 사용)
      final current = elapsedTime.value;
      final increment = Duration(
        microseconds: (dt * 1e6).toInt(), // dt를 Duration으로 변환
      );
      elapsedTime.value = current + increment;

    // 패턴 업데이트만 해주면, 내부에서 적 스폰을 알아서 함
    patternController.update(dt);
    }
  }

  /// 점수 추가 로직 (적 처치, 아이템 획득 등에서 사용)
  void addScore(int delta) {
    score.value += delta;
    // TODO :: 점수추가로직 구현하기
  }

  /// Player가 HP를 잃을 때마다 호출해서 HP 비율 업데이트
  void updatePlayerHpRatio({
    required int currentHp,
    required int maxHp,
  }) {
    if (maxHp <= 0) {
      playerHpRatio.value = 0;
    } else {
      playerHpRatio.value =
          (currentHp / maxHp).clamp(0.0, 1.0);
    }

    // 🔥 숫자도 같이 업데이트
    playerCurrentHp.value = currentHp;
    playerMaxHp.value = maxHp;
  }

  void onPlayerDead() {
    if (isGameOver) return;
    
    isGameOver = true;
    isGameOverNotifier.value = true;
    gameRef.remove(player);

    // 🔊 BGM 중지
    FlameAudio.bgm.stop();

    // 🔊 게임오버 효과음 1회 재생
    // 경로는 프로젝트에 맞게 조정해줘 (예: 'bgm/gameover.mp3' or 'effects/gameover.mp3')
    FlameAudio.play(Map1Assets.timeoutSfx, volume: sfxVolume);

    print('게임오버');
  }


  @override
  void onRemove() {
    // Game이 완전히 제거될 때 풀 정리 (선택이지만 해주면 깔끔)
    enemyCrashPool.dispose();
    itemGetPool.dispose();
    super.onRemove();
  }

  @override
  void onMouseMove(PointerHoverInfo info) {
    // Web / GameOver 체크는 컨트롤러에서 해도 되고, 여기서 일부 해도 됨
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

}

// ─────────────────────────────────────────
// Map1 전용 플레이어: 화면 클램프 + onDeath 처리 override
// ─────────────────────────────────────────
class Map1Player extends Player with HasGameRef<Map1Game> {
  Map1Player({
      required PlayerSkin skin,
    })
      : super(
          baseAbility: const PlayerAbility(
            maxHp: 10,
            moveSpeed: 260,
          ),
          playerSkin: skin,
        ) {
      // ✅ Map1에서는 외부 입력(마우스/터치)로만 위치 제어
      enableAutoMove = false;     
    }

  @override
  void update(double dt) {
    super.update(dt);

    // 화면 경계 안에만 있도록 X 좌표 클램프
    final halfWidth = size.x / 2;
    final halfHeight = size.y / 2;
    final maxX = gameRef.size.x - halfWidth;
    final minX = halfWidth;
    final maxY = gameRef.size.y - halfHeight;
    final minY = halfHeight;

    if (position.x < minX) position.x = minX;
    if (position.x > maxX) position.x = maxX;
    if (position.y < minY) position.y = minY;
    if (position.y > maxY) position.y = maxY;
  }

  @override
  void onDamageHit(int damage) {
    super.onDamageHit(damage); // Player의 HP 감소 처리

    // 현재 HP 비율 갱신
    gameRef.updatePlayerHpRatio(
      currentHp: currentHp,
      maxHp: maxHp,
    );
  }

  @override
  void onDeath() {
    super.onDeath(); // 사실상 아무것도 없음.
    gameRef.onPlayerDead();
  }
}

// ─────────────────────────────────────────
// Map1 전용 Enemy: 아래로 떨어지다가 화면 밖이면 제거
// ─────────────────────────────────────────
class Map1Enemy extends Enemy with HasGameRef<Map1Game> {
  static const List<String> audioAssets = [
    Map1Assets.crashSfx,
  ];

  Map1Enemy({
    required Vector2 initialPosition,
    int attackPower = 1,
    String? spritePath,                             // ✅ 스프라이트 경로
    InteractableHitboxShape hitboxShape = InteractableHitboxShape.circle, // ✅ 히트박스 형태
    Vector2? size,                                  // 필요하면 사이즈도
    Vector2? velocity,                              // 필요하면 속도도
  }) : super(
          position: initialPosition,
          attackPower: attackPower,
          spritePath: spritePath,                   // ✅ Enemy로 전달
          hitboxShape: hitboxShape,                 // ✅ Enemy로 전달
          size: size,
          velocity: velocity,
        );
    
  @override
  Future<void> onLoad() async{
  // Map1Enemy가 로딩될 때
  super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);

  // 완전히 아래로 사라짐
  if (position.y - size.y / 2 > gameRef.size.y + 40) {
    removeFromParent();
  }

  // 완전히 위로 사라짐
  if (position.y + size.y / 2 < -300) {
    removeFromParent();
  }

  // 완전히 오른쪽으로 사라짐
  if (position.x - size.x / 2 > gameRef.size.x + 40) {
    removeFromParent();
  }

  // 완전히 왼쪽으로 사라짐
  if (position.x + size.x / 2 < -40) {
    removeFromParent();
  }

    // 여기에 탄막 패턴, 좌우 흔들림, 속도 변화 등 추가 가능:
    // position.x += sin(gameRef.currentTime * 2) * 50 * dt; 같은 느낌으로
  }

  @override
  void onHitPlayerCore({
    required Player player,
    required Set<Vector2> intersectionPoints,
    required ShapeHitbox playerHitbox,
  }) {
    // 여기서부터는 네가 기존에 Map1Enemy.onCollisionStart 안에서
    // 작성했던 로직을 그대로 옮기면 됨

    print('[Map1Enemy] Player Core와 충돌!');

    // 1) 플레이어에게 데미지
    player.onDamageHit(attackPower);

    // 2) 효과음 재생
    gameRef.enemyCrashPool.start(volume: gameRef.sfxVolume);

    // 3) 텍스트 이펙트
    final hitPosition = intersectionPoints.isNotEmpty
        ? intersectionPoints.first
        : player.position.clone();

    gameRef.add(
      DamageText(
        position: hitPosition + Vector2(0, -50),
        text: 'HP - $attackPower',
      ),
    );

    // 4) 적 제거
    removeFromParent();
  }

  // 필요하면 Body판정용으로도 오버라이드 가능
  @override
  void onHitPlayerBody({
    required Player player,
    required Set<Vector2> intersectionPoints,
    required ShapeHitbox playerHitbox,
  }) {
    // Map1에서는 몸에 스쳐도 죽는다 / 무시한다 등 맵별 규칙 가능
  }

}