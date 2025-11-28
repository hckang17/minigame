class MapAssets {
  final List<String> imageAssets;
  final List<String> audioAssets;

  const MapAssets({
    this.imageAssets = const [],
    this.audioAssets = const [],
  });

  /// 다른 MapAssets랑 합치기 (중복 제거)
  MapAssets merge(MapAssets other) {
    final imageSet = {...imageAssets, ...other.imageAssets};
    final audioSet = {...audioAssets, ...other.audioAssets};

    return MapAssets(
      imageAssets: imageSet.toList(),
      audioAssets: audioSet.toList(),
    );
  }
}