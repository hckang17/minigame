import 'package:flame/components.dart';
import 'package:mygame/source/interactable_object.dart';
import 'package:mygame/source/player.dart';

/// 플레이어 몸체와 닿았을 때 한 번만 획득되는 오브젝트용 공통 동작.
mixin Collectible on InteractableObject {
  bool _isCollected = false;

  void collect(Player player, Set<Vector2> intersectionPoints) {
    if (_isCollected || isRemoving || isRemoved) return;
    _isCollected = true;
    onCollected(player, intersectionPoints);
    removeFromParent();
  }

  void onCollected(Player player, Set<Vector2> intersectionPoints);
}
