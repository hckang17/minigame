import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/model/setting.dart';

class SettingViewModel extends StateNotifier<Setting> {
  SettingViewModel() : super(Setting());

  void setVolume(double value) {
    state = state.copyWith(volume: value);
    print("[settingDataProvider] 볼륨을 변경하였습니다. volume:$value");
  }

  double getVolume(){
    return state.volume;
  }
}

final settingProvider =
    StateNotifierProvider<SettingViewModel, Setting>((ref) {
  return SettingViewModel();
});