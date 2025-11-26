class Setting {
  final double bgmVolume; // BGM 볼륨 (0.0 ~ 1.0)
  final double sfxVolume; // 효과음(SFX) 볼륨 (0.0 ~ 1.0)

  const Setting({
    this.bgmVolume = 0.5,
    this.sfxVolume = 0.5,
  });

  Setting copyWith({
    double? bgmVolume,
    double? sfxVolume,
  }) {
    return Setting(
      bgmVolume: bgmVolume ?? this.bgmVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
    );
  }

  // 🔥 Hive 저장용 직렬화
  Map<String, dynamic> toJson() {
    return {
      'bgmVolume': bgmVolume,
      'sfxVolume': sfxVolume,
    };
  }

  // 🔥 Hive 로드용 역직렬화
  factory Setting.fromJson(Map<String, dynamic> json) {
    double _toDouble(dynamic v, double defaultValue) {
      if (v == null) return defaultValue;
      if (v is double) return v;
      if (v is num) return v.toDouble();
      return defaultValue;
    }

    return Setting(
      bgmVolume: _toDouble(json['bgmVolume'], 0.5),
      sfxVolume: _toDouble(json['sfxVolume'], 0.5),
    );
  }

  @override
  String toString() {
    return 'Setting(bgmVolume: $bgmVolume, sfxVolume: $sfxVolume)';
  }
}