// import 'package:flame/game.dart';
// import 'package:flame/components.dart';

// class MyGame extends FlameGame {
//   MyGame({required this.initialVolume});

//   final double initialVolume;

//   late double _volume;

//   @override
//   Future<void> onLoad() async {
//     await super.onLoad();

//     _volume = initialVolume;

//     final circle = CircleComponent(
//       radius: 30,
//     )
//       ..anchor = Anchor.center
//       ..position = size / 2;

//     add(circle);
//   }

//   @override
//   void update(double dt) {
//     super.update(dt);
//     // _volume 기반 로직이 필요하면 여기서 사용
//   }
// }