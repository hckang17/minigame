import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flame/flame.dart';

import 'package:mygame/model/character_ability.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/model/skin_ability.dart';

// 🔥 방금 만든 Hitbox 클래스 import
import 'player_hitbox.dart';

class Player extends CircleComponent with KeyboardHandler, CollisionCallbacks {
  Player({
    PlayerAbility? baseAbility,
    required PlayerSkin playerSkin,
    double radius = 5.0, // 실제 Enemy HitPoint는 작게 만들자.
    Anchor anchor = Anchor.center,
  })  : _baseAbility = baseAbility ?? const PlayerAbility(),
        _skin = playerSkin,
        super(
          radius: radius,
          anchor: anchor,
        ) {
    // 최종 능력치 계산 (기본 + 스킨 보너스)
    final SkinAbility skinAbility = _skin.skinAbility;

    _ability = _baseAbility.addBonus(
      maxHpBonus: skinAbility.maxHpBonus,
      moveSpeedBonus: skinAbility.moveSpeedBonus,
      goldBonusRateBonus: skinAbility.goldBonusRateBonus,
      expBonusRateBonus: skinAbility.expBonusRateBonus,
      goldBonusBonus: skinAbility.goldBonus,
      expBonusBonus: skinAbility.expBonus,
    );

    currentHp = _ability.maxHp;
  }

  // ✅ 기본 이동 사용 여부 (키보드 + 조이스틱 방향)
  bool enableAutoMove = true;

  /// 기본 능력치 (레벨, 캐릭터 타입 등)
  final PlayerAbility _baseAbility;

  /// 플레이어 스킨
  final PlayerSkin _skin;
  PlayerSkin get skin => _skin;

  /// 실제로 게임에서 사용되는 최종 능력치
  late final PlayerAbility _ability;
  PlayerAbility get ability => _ability;

  int get maxHp => _ability.maxHp;
  double get moveSpeed => _ability.moveSpeed;
  double get goldBonusRate => _ability.goldBonusRate;
  double get expBonusRate => _ability.expBonusRate;

  /// 현재 체력
  late int currentHp;

  // ── PC용 키 입력 상태 ──
  bool _moveLeft = false;
  bool _moveRight = false;
  bool _moveUp = false;
  bool _moveDown = false;

  // ── 조작패드/조이스틱에서 넣어줄 방향 ──
  Vector2 _padDirection = Vector2.zero();

  /// 스킨에 의해 실제로 화면에 그려질 스프라이트 컴포넌트
  PositionComponent? _spriteComponent;

  /// Enemy 피격용(심장부) Hitbox
  late final PlayerCoreHitbox enemyHitbox;

  /// SugarCream 등 Plus요소와의 충돌용, 몸 전체 Hitbox
  late final PlayerBodyHitbox pickupHitbox;

  /// 조이스틱에서 방향을 넣어줄 때 사용
  void setPadDirection(Vector2 dir) {
    _padDirection = dir;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // ✅ 스킨 스프라이트 로딩
    await _loadSkinSprite();

    // 1) Enemy 데미지용 코어 Hitbox (작은 원형)
    enemyHitbox = PlayerCoreHitbox(radius: radius);
    enemyHitbox.renderShape = debugMode;
    add(enemyHitbox);

    // 2) (디버깅용) 코어 시각화 서클 - 필요 없으면 통째로 지워도 됨
    final hitVisual = CircleComponent(
      radius: radius,
      paint: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFFF00FF), // 눈에 띄는 색
    )
      ..anchor = Anchor.center
      ..position = Vector2.zero()
      ..priority = 1; // 스프라이트 위에 그리기
    if (debugMode) {
      add(hitVisual);
    }

    // 3) Plus 아이템용 몸 전체 Hitbox (스프라이트 전체 기준)
    if (_spriteComponent != null) {
      // scale이 반영된 실제 화면상의 스프라이트 크기
      final Vector2 spriteSize = _spriteComponent!.scaledSize;

      pickupHitbox = PlayerBodyHitbox(size: spriteSize);
      pickupHitbox.renderShape = debugMode;
      add(pickupHitbox);
    } else {
      // 스킨 로딩 실패 등 예외 상황 대비 fallback
      pickupHitbox = PlayerBodyHitbox(
        size: Vector2.all(radius * 2),
      );
      pickupHitbox.renderShape = debugMode;
      add(pickupHitbox);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // ⛔ 외부에서 직접 position을 제어할 때는 이동 로직을 막는다.
    if (!enableAutoMove) {
      return;
    }

    final dir = Vector2.zero();

    if (_moveLeft) dir.x -= 1;
    if (_moveRight) dir.x += 1;
    if (_moveUp) dir.y -= 1;
    if (_moveDown) dir.y += 1;

    dir.x += _padDirection.x;
    dir.y += _padDirection.y;

    if (dir.length2 > 0) {
      dir.normalize();
      position += dir * moveSpeed * dt; // ability에서 가져온 이동속도
    }
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    _moveLeft = keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA);

    _moveRight = keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD);

    _moveUp = keysPressed.contains(LogicalKeyboardKey.arrowUp) ||
        keysPressed.contains(LogicalKeyboardKey.keyW);

    _moveDown = keysPressed.contains(LogicalKeyboardKey.arrowDown) ||
        keysPressed.contains(LogicalKeyboardKey.keyS);

    return true;
  }

  /// 스킨 정보(_skin.spritePath)를 이용해 SpriteComponent를 로딩해서
  /// Player의 자식으로 붙인다.
  Future<void> _loadSkinSprite() async {
    try {
      // Flame의 전역 이미지 캐시에서 spritePath 이미지를 로드
      final image = await Flame.images.load(_skin.spritePath);

      if (_skin.isAnimated) {
        final frameSize = Vector2(
          _skin.frameWidth!.toDouble(),
          _skin.frameHeight!.toDouble(),
        );
        final animation = SpriteAnimation.fromFrameData(
          image,
          SpriteAnimationData.sequenced(
            amount: _skin.frameCount!,
            stepTime: _skin.stepTime ?? 0.1,
            textureSize: frameSize,
          ),
        );
        _spriteComponent = SpriteAnimationComponent(
          animation: animation,
          size: frameSize,
        );
      } else {
        _spriteComponent = SpriteComponent(sprite: Sprite(image));
      }

      _spriteComponent!
        ..anchor = Anchor.center
        ..position = Vector2.zero()
        ..priority = 0;

      // 🔧 사이즈 조절 (예: 절반 크기)
      _spriteComponent!.scale = Vector2.all(0.5);

      add(_spriteComponent!);
    } catch (e) {
      // 이미지 로딩 실패 시 디버깅용 로그 및 임시 색상 표시
      debugPrint('[Player] 스킨 스프라이트 로딩 실패: $e');
      paint = Paint()..color = const Color(0xFF00FFAA);
    }
  }

  // ─────────────────────────────────────────
  // HP / 데미지 처리
  // ─────────────────────────────────────────
  void onDamageHit(int damage) {
    currentHp -= damage;
    debugPrint('[Player] 남은 HP : $currentHp');
    if (currentHp <= 0) {
      currentHp = 0;
      debugPrint('[Player] onDeath호출!!');
      onDeath();
    }
  }

  void onDeath() {
    // Map1Player, Map2Player 등에서 override
  }
}
