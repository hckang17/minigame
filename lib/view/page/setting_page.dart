import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/provider/settingDataProvider.dart';

class SettingPage extends ConsumerWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(settingProvider);
    final viewModel = ref.read(settingProvider.notifier);

    final volume = setting.volume;
    print("[SettingPage] 현재 볼륨 : $volume");

    return Scaffold(
      appBar: AppBar(
        title: const Text('설정'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                const Text('볼륨'),
                const SizedBox(width: 16),
                Expanded(
                  child: Slider(
                    value: volume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    label: volume.toStringAsFixed(1),
                    onChanged: (value) {
                      viewModel.setVolume(value);
                    },
                  ),
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    (volume * 100).round().toString(),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              '현재 볼륨: ${(volume * 100).round()}%',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}