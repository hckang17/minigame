import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/maps/map2/map2.dart';
import 'package:mygame/source/maps/map2/map2_assets_const.dart';
import 'package:mygame/source/maps/map_common_assets.dart';


/// 🍪 Cookie Enemy 01
/// - 스킨: enemy_skin/cookie/cookie_e1.png
/// - 히트박스: 사각형
class CookieE1Enemy extends Map2Enemy {

  static const List<String> imageAssets = [
    Map2Assets.cookieE1Skin,
  ];

  static const List<String> audioAssets = [
    // 개별 고유 효과음이 있다면 여기에, 없으면 빈 리스트
  ];

  static const MapAssets assets = MapAssets(
    imageAssets: imageAssets,
    audioAssets: audioAssets,
  );

  /// Cookie enemy가 공용으로 소유할 랜덤 객체
  static final math.Random _rand = math.Random();

  CookieE1Enemy({
    required Vector2 initialPosition,
    int attackPower = 3,
    Vector2? size,
    Vector2? velocity,
  }) : super(
          initialPosition: initialPosition,
          attackPower: attackPower,
          spritePath: Map2Assets.cookieE1Skin, // Cookie assets의 위치가 바뀌면 수정해야함.
          hitboxShape: InteractableHitboxShape.rectangle,
          size: size ?? Vector2(32, 32),
          velocity: velocity ?? Vector2(0, 130),
        ) {
        /// Cookie는 랜덤한 각도만큼 돌아가있는 상태로 그려짐
        final double startAngle = _rand.nextDouble() * 2 * math.pi;
        angle = startAngle;
      }
}