// lib/game/maps/map1.dart
import 'dart:ui' as ui;
import 'package:flame/text.dart';  // Flame의 TextStyle
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/painting.dart';
import 'package:mygame/model/character_ability.dart';
import 'package:mygame/model/setting.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/model/user_data.dart';
import 'package:mygame/source/maps/map_common_assets.dart';
import 'package:mygame/source/maps/map_base.dart';
import '../../player/player.dart';
import '../../enemy/enemy.dart';
import 'package:flame_audio/flame_audio.dart';
import 'map1_pattern.dart';
import 'package:flutter/foundation.dart';

class Map1Game extends BaseStageGame
    with HasCollisionDetection, HasKeyboardHandlerComponents, HasGameRef, PanDetector {
  Map1Game({
    required this.setting,
    required this.userData,
  });

  /// 🔹 이 맵이 "직접" 사용하는 기본 assets (BGM, 게임오버 효과음 등)
  static const MapAssets baseAssets = MapAssets(
    imageAssets: [
      // Map1이 직접 로드하는 배경/오브젝트 이미지가 있다면 여기 추가
      // 예: 'backgrounds/map1_bg.png',
    ],
    audioAssets: [
      'bgm/bgm_1.mp3',
      'effects/timeout.mp3',
    ],
  );

  /// 🔹 Map1 전체에서 필요한 모든 assets (패턴/Enemy 포함)
  static MapAssets collectAssets() {
    // baseAssets + 패턴컨트롤러에서 쓰는 enemy assets
    return baseAssets.merge(Map1PatternController.assets);
  }


  final Setting setting;
  final UserData userData;
  static const String mapCode = "map1";

  // ───────── Map1 Setting변수 
  late double bgmVolume;    // bgm 볼륨
  late double sfxVolume;    // 효과음 볼륨
  bool isGameOver = false;  // 게임이 진행중인지 아닌지 체크하는 변수

  /// 플레이어
  late Map1Player player;
  late final PlayerAbility playerAbility;

  /// 조이스틱
  late JoystickComponent? joystick;   // 🔥 추가

  /// Map1에서 읽어드릴 패턴 컨트롤러로
  late Map1PatternController patternController;

  /// 👇 게임 전체에서 공유할 공식 타이머 & 점수
  final ValueNotifier<Duration> elapsedTime = ValueNotifier(Duration.zero);
  final ValueNotifier<int> score = ValueNotifier(0);

  /// 플레이어 HP 비율 (0.0 ~ 1.0)
  final ValueNotifier<double> playerHpRatio = ValueNotifier(1.0);

  /// 🔥 HP 숫자 노출용
  final ValueNotifier<int> playerCurrentHp = ValueNotifier(0);
  final ValueNotifier<int> playerMaxHp = ValueNotifier(0);

  /// Flutter 쪽에서 구독할 GameOver 상태
  final ValueNotifier<bool> isGameOverNotifier = ValueNotifier(false);


  /// 🚩 Map1이 로딩될 때 진행되는 것
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    bgmVolume = setting.bgmVolume;
    sfxVolume = setting.sfxVolume;

    FlameAudio.bgm.stop();
    await FlameAudio.bgm.play('bgm/bgm_1.mp3', volume: bgmVolume);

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
    
    // 조이스틱 생성 (오른쪽 아래) Mobile환경일때만 생성
    if(!kIsWeb) {
      final knobPaint = Paint()..color = const Color(0xFFFFFFFF);
      final backgroundPaint = Paint()..color = const Color(0x55FFFFFF);

      joystick = JoystickComponent(
        knob: CircleComponent(radius: 22, paint: knobPaint),
        background: CircleComponent(radius: 40, paint: backgroundPaint),
        margin: const EdgeInsets.only(
          right: 40,
          bottom: 40,
        ),
      )
      ..anchor = Anchor.bottomRight;          // 오른쪽 아래 기준

      add(joystick!);
    }

    // 패턴 컨트롤러 생성
    patternController = Map1PatternController(this);

    // 초기 HP 비율 세팅
    playerHpRatio.value = 1.0;    
  }
  

  @override
  void update(double dt) {
    super.update(dt);

    if (!isGameOver) {
      // ⏱ 공식 타이머 업데이트 (UI와 게임 로직에서 같이 사용)
      final current = elapsedTime.value;
      final increment = Duration(
        microseconds: (dt * 1e6).toInt(), // dt를 Duration으로 변환
      );
      elapsedTime.value = current + increment;

      // 🔥 조이스틱 방향을 Player로 전달
      _updatePlayerByJoystick();

    // 패턴 업데이트만 해주면, 내부에서 적 스폰을 알아서 함
    patternController.update(dt);
    }
  }

  void _updatePlayerByJoystick() {
    // 조이스틱이 없거나 아직 추가 안 됐으면 패스
    if (kIsWeb || joystick == null) {
      player.setPadDirection(Vector2.zero());
      return;
    }

    // JoystickComponent에는 현재 입력 방향을 나타내는 delta가 있음
    // (배경 중심 기준으로 knob 위치)
    final delta = joystick!.delta.clone();

    if (delta.length < 0.1) {
      // 입력 거의 없음
      player.setPadDirection(Vector2.zero());
      return;
    }

    // -1.0 ~ 1.0 범위의 방향 벡터로 정규화
    delta.normalize();
    player.setPadDirection(delta);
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
    FlameAudio.play('effects/timeout.mp3', volume: sfxVolume);

    print('게임오버');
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
        );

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
  void onHit(int damage) {
    super.onHit(damage); // Player의 HP 감소 처리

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
    'effects/crash-3.mp3',
  ];

  Map1Enemy({
    required Vector2 initialPosition,
    int attackPower = 1,
    String? spritePath,                             // ✅ 스프라이트 경로
    EnemyHitboxShape hitboxShape = EnemyHitboxShape.circle, // ✅ 히트박스 형태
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
  
  late AudioPool crash_effect;
  
  @override
  Future<void> onLoad() async{
  // Map1Enemy가 로딩될 때
  super.onLoad();
  crash_effect = await FlameAudio.createPool(
    'effects/crash-3.mp3',
    maxPlayers: 3
  );
  }

  @override
  void update(double dt) {
    super.update(dt);

  // 완전히 아래로 사라짐
  if (position.y - size.y / 2 > gameRef.size.y + 40) {
    removeFromParent();
  }

  // 완전히 위로 사라짐
  if (position.y + size.y / 2 < -40) {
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
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    // Player와 충돌했을 때만 처리
    if (other is Map1Player) {
      // 1) 플레이어에게 데미지 주기 (Enemy 기본 로직 활용)
      other.onHit(attackPower);

      // 2) 효과음 재생
      crash_effect.start(volume: gameRef.sfxVolume);

      // 3) 충돌 위치에 데미지 텍스트 추가
      // intersectionPoints가 비어있을 수도 있으니 fallback으로 플레이어 위치 사용
      final hitPosition = intersectionPoints.isNotEmpty
          ? intersectionPoints.first
          : other.position.clone();

      gameRef.add(
        DamageText(
          position: hitPosition,
          text: 'HP - $attackPower',   // 🔥 데미지 값 반영
        ),
      );

      // 4) 적은 충돌 후 제거
      removeFromParent();
    }
  }
}

// 맨 아래에 추가
class DamageText extends TextComponent {
  double _life = 0.8; // 몇 초 동안 보일지

  DamageText({
    required Vector2 position,
    required String text,
  }) : super(
          text: text,
          position: position,
          anchor: Anchor.center,
          textRenderer: TextPaint(
            style: TextStyle(     // ← 여기!
              fontSize: 25,
              color: ui.Color.fromARGB(128, 255, 0, 0),
            ),
          ),
        );

  @override
  void update(double dt) {
    super.update(dt);

    _life -= dt;
    // 살짝 위로 올라가는 연출
    position.y -= 30 * dt;

    if (_life <= 0) {
      removeFromParent();
    }
  }
}
