import 'package:flutter/material.dart';
import 'package:mygame/provider/settingDataProvider.dart';
import 'gamepage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(settingProvider);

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
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => GamePage(
                      initialVolume: setting.volume,   // ⭐ 볼륨 전달!
                    ),
                  ),
                );
              },
              child: const Text('게임 시작'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}