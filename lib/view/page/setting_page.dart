import 'package:flutter/material.dart';
import '../../model/setting.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  late double _volume;

  @override
  void initState() {
    super.initState();
    _volume = appSetting.volume; // 현재 설정값으로 초기화
  }

  @override
  Widget build(BuildContext context) {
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
                    value: _volume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    label: _volume.toStringAsFixed(1),
                    onChanged: (value) {
                      setState(() {
                        _volume = value;
                        appSetting.volume = value; // 전역 설정 갱신
                      });
                    },
                  ),
                ),
                SizedBox(
                  width: 40, 
                  child: Text(
                    (_volume * 100).round().toString(),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              '현재 볼륨: ${(appSetting.volume * 100).round()}%',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}