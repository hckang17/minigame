import 'package:flame/game.dart';
import 'package:flame/components.dart';

class MyGame extends FlameGame {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // 예시: 가운데에 하얀 원 하나 그려보기
    final circle = CircleComponent(
      radius: 30,
    )
      ..anchor = Anchor.center
      ..position = size / 2;

    add(circle);
  }

  @override
  void update(double dt) {
    super.update(dt);
    // 매 프레임마다 돌아가는 로직 (dt는 지난 시간)
  }
}