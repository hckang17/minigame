import 'package:flutter/material.dart';
import 'package:flame/game.dart';

import '../mygame.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    final myGame = MyGame();

    return Scaffold(
      body: Stack(
        children: [
          // 실제 게임 화면
          GameWidget<MyGame>(
            game: myGame,
          ),

          // 예시: 왼쪽 위에 뒤로가기 버튼 하나
          Positioned(
            top: 32,
            left: 16,
            child: SafeArea(
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
