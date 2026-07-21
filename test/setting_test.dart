import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/model/setting.dart';

void main() {
  test('copyWith는 전달하지 않은 debug 값을 보존한다', () {
    const setting = Setting(isDebugMode: true);
    final changed = setting.copyWith(bgmVolume: 0.8);

    expect(changed.isDebugMode, isTrue);
    expect(changed.bgmVolume, 0.8);
  });

  test('JSON 왕복 시 모든 설정을 보존한다', () {
    const setting = Setting(
      bgmVolume: 0.2,
      sfxVolume: 0.9,
      isDebugMode: true,
    );

    final restored = Setting.fromJson(setting.toJson());

    expect(restored.bgmVolume, 0.2);
    expect(restored.sfxVolume, 0.9);
    expect(restored.isDebugMode, isTrue);
  });
}
