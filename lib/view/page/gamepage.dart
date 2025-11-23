import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:mygame/source/maps/map1.dart';

/*
  실제로 게임이 작동하는 부분
*/

class GamePage extends StatelessWidget {
  const GamePage({
    super.key,
    required this.initialVolume,
  });

  final double initialVolume;

  @override
  Widget build(BuildContext context) {
    final game = Map1Game(initialVolume: initialVolume);

    return Scaffold(
      body: Stack(
        children: [
          GameWidget<Map1Game>(
            game: game,
          ),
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