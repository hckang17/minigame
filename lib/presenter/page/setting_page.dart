import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/provider/setting_data_provider.dart';

class SettingPage extends ConsumerWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(settingProvider);
    final viewModel = ref.read(settingProvider.notifier);

    final bgmVolume = setting.bgmVolume;
    final sfxVolume = setting.sfxVolume;

    debugPrint("[SettingPage] 현재 BGM 볼륨 : $bgmVolume");
    debugPrint("[SettingPage] 현재 SFX 볼륨 : $sfxVolume");

    return Scaffold(
      appBar: AppBar(
        title: const Text('설정'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ───────── BGM 볼륨 ─────────
            Row(
              children: [
                const Text('BGM'),
                const SizedBox(width: 16),
                Expanded(
                  child: Slider(
                    value: bgmVolume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    label: bgmVolume.toStringAsFixed(1),
                    onChanged: (value) {
                      viewModel.setBgmVolume(value);
                    },
                  ),
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    (bgmVolume * 100).round().toString(),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '배경음 볼륨: ${(bgmVolume * 100).round()}%',
                style: const TextStyle(fontSize: 14),
              ),
            ),

            const SizedBox(height: 24),

            // ───────── SFX 볼륨 ─────────
            Row(
              children: [
                const Text('SFX'),
                const SizedBox(width: 16),
                Expanded(
                  child: Slider(
                    value: sfxVolume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    label: sfxVolume.toStringAsFixed(1),
                    onChanged: (value) {
                      viewModel.setSfxVolume(value);
                    },
                  ),
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    (sfxVolume * 100).round().toString(),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '효과음 볼륨: ${(sfxVolume * 100).round()}%',
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('충돌 영역 표시'),
              subtitle: const Text('개발 중 플레이어와 오브젝트의 히트박스를 표시합니다.'),
              value: setting.isDebugMode,
              onChanged: viewModel.setDebugMode,
            ),
          ],
        ),
      ),
    );
  }
}
