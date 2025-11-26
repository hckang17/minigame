import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/model/setting.dart';
import 'package:mygame/services/hive_service.dart';

class SettingDataNotifier extends StateNotifier<Setting> {
  static const String _hiveKey = 'setting_data';

  SettingDataNotifier() : super(const Setting()) {
    _loadFromHive();
  }

  // 🔽 Hive에서 설정 로드
  Future<void> _loadFromHive() async {
    try {
      // Hive가 아직 안 열려있다면 초기화
      if (!HiveService.checkHive()) {
        final ok = await HiveService.initHive();
        if (!ok) {
          print('[settingDataProvider] Hive 초기화 실패. 기본값 사용');
          return;
        }
      }

      final jsonString = await HiveService.retrieveData(_hiveKey);
      if (jsonString == null) {
        print('[settingDataProvider] 저장된 Setting 없음. 기본값 사용');
        return;
      }

      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      final loaded = Setting.fromJson(map);
      state = loaded;
      print('[settingDataProvider] Hive에서 Setting 로드: $loaded');
    } catch (e) {
      print('[settingDataProvider] Hive 로드 중 예외 발생: $e');
    }
  }

  // 🔽 현재 state를 Hive에 저장
  Future<void> _saveToHive() async {
    try {
      await HiveService.saveData(_hiveKey, state.toJson());
      print('[settingDataProvider] Hive에 Setting 저장 완료: $state');
    } catch (e) {
      print('[settingDataProvider] Hive 저장 중 예외 발생: $e');
    }
  }

  // ─────────────────────────────────
  // BGM 볼륨
  // ─────────────────────────────────
  void setBgmVolume(double value) {
    final clamped = value.clamp(0.0, 1.0);
    state = state.copyWith(bgmVolume: clamped);
    print("[settingDataProvider] BGM 볼륨 변경: $clamped");
    _saveToHive();
  }

  double getBgmVolume() {
    return state.bgmVolume;
  }

  // ─────────────────────────────────
  // SFX 볼륨
  // ─────────────────────────────────
  void setSfxVolume(double value) {
    final clamped = value.clamp(0.0, 1.0);
    state = state.copyWith(sfxVolume: clamped);
    print("[settingDataProvider] SFX 볼륨 변경: $clamped");
    _saveToHive();
  }

  double getSfxVolume() {
    return state.sfxVolume;
  }
}

final settingProvider =
    StateNotifierProvider<SettingDataNotifier, Setting>((ref) {
  return SettingDataNotifier();
});