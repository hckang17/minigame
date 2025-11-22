import 'package:flutter/material.dart';
import 'gamepage.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Flame Game'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () {
                // 게임 화면으로 이동
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const GamePage(),
                  ),
                );
              },
              child: const Text('게임 시작'),
            ),
            const SizedBox(height: 16),
            // 나중에 옵션, 랭킹 등 버튼 추가 가능
            // ElevatedButton(onPressed: () {}, child: const Text('옵션')),
          ],
        ),
      ),
    );
  }
}
