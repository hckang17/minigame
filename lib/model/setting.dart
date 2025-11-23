import 'package:flutter_riverpod/flutter_riverpod.dart';

// class SettingState {
//   final double volume; // 0.0 ~ 1.0

//   const SettingState({
//     this.volume = 0.5,
//   });

//   SettingState copyWith({double? volume}) {
//     return SettingState(
//       volume: volume ?? this.volume,
//     );
//   }
// }

// class SettingViewModel extends StateNotifier<SettingState> {
//   SettingViewModel() : super(const SettingState());

//   void setVolume(double value) {
//     state = state.copyWith(volume: value);
//   }
// }

// /// 앱 전체에서 사용할 Setting Provider
// final settingProvider =
//     StateNotifierProvider<SettingViewModel, SettingState>((ref) {
//   return SettingViewModel();
// });

class Setting {
  final double volume;

  Setting({
    this.volume = 0.5,
  });

  Setting copyWith({
    double? volume,
  }) {
    return Setting(
      volume: volume ?? this.volume,
    );
  }
}