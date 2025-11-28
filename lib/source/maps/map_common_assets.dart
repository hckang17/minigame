class MapAssets {
  final List<String> imageAssets;
  final List<String> audioAssets;

  const MapAssets({
    this.imageAssets = const [],
    this.audioAssets = const [],
  });

  /// 다른 MapAssets와 합치기 (중복 제거)
  MapAssets merge(MapAssets other) {
    return MapAssets(
      imageAssets: {
        ...imageAssets,
        ...other.imageAssets,
      }.toList(),
      audioAssets: {
        ...audioAssets,
        ...other.audioAssets,
      }.toList(),
    );
  }

  /// 여러 개를 한 번에 합치기
  static MapAssets combine(Iterable<MapAssets> list) {
    final Set<String> images = {};
    final Set<String> audios = {};

    for (final assets in list) {
      images.addAll(assets.imageAssets);
      audios.addAll(assets.audioAssets);
    }

    return MapAssets(
      imageAssets: images.toList(),
      audioAssets: audios.toList(),
    );
  }
}

class GameCommonAssets {
  static const MapAssets assets = MapAssets(
    imageAssets: [
      // 필요하면 여기에도 공통 UI 이미지 넣을 수 있음
      // 'assets/images/ui/information_board.png',
    ],
    audioAssets: [
      'effects/game_start_echo.mp3',
      'effects/gameover.mp3',       // 실제 파일명이 timeout.mp3면 거기에 맞춰 수정
    ],
  );
}