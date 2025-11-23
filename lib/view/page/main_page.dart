import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/provider/settingDataProvider.dart';
import '../../router/app_router.dart';

class MainPage extends ConsumerWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(settingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Main Menu'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () {
                // 현재 설정된 볼륨을 게임 화면으로 전달
                Navigator.of(context).pushNamed(
                  AppRoutes.game,
                  arguments: setting.volume,
                );
              },
              child: const Text('게임 시작'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamed(AppRoutes.setting);
              },
              child: const Text('설정'),
            ),
          ],
        ),
      ),
    );
  }
}