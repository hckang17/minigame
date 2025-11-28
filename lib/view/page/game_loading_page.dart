import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame/flame.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:mygame/model/setting.dart';
import 'package:mygame/model/user_data.dart';

import 'package:mygame/provider/settingDataProvider.dart';
import 'package:mygame/provider/userDataProvider.dart';
import 'package:mygame/source/maps/map1/map1.dart';
import 'package:mygame/source/maps/map_assets.dart';
import 'package:mygame/view/page/game_page.dart';

/// Map1을 위한 로딩 페이지
/// - 이미지, 오디오 등 필요한 리소스를 미리 로드
/// - 로딩 중에는 게임 규칙/팁 텍스트를 표시
class GameLoadingPage extends ConsumerStatefulWidget {
  const GameLoadingPage({
    super.key,
    required this.mapCode,
  });

  final String mapCode;

  @override
  ConsumerState<GameLoadingPage> createState() => _GameLoadingPageState();
}

class _GameLoadingPageState extends ConsumerState<GameLoadingPage> {
  late Future<void> _loadingFuture;
  double _progress = 0.0;
  bool _didNavigate = false;

  @override
  void initState() {
    super.initState();

    final setting = ref.read(settingProvider);
    final userData = ref.read(userDataProvider);

    _loadingFuture = _preloadAssets(
      mapCode: widget.mapCode,
      setting: setting,
      userData: userData,
    );
  }

  // 🔹 mapCode → 해당 맵이 필요로 하는 assets 집합
  MapAssets _resolveAssetsByMapCode(String mapCode) {
    switch (mapCode) {
      case Map1Game.mapCode:
        return Map1Game.collectAssets();
      // TODO: map2, map3 나오면 여기에 추가
      default:
        throw UnsupportedError('Unknown mapCode: $mapCode');
    }
  }

  Future<void> _preloadAssets({
    required String mapCode,
    required Setting setting,
    required UserData userData,
  }) async {
    final assets = _resolveAssetsByMapCode(mapCode);

    final images = assets.imageAssets;
    final audios = assets.audioAssets;
    final totalCount = images.length + audios.length;

    if (totalCount == 0) {
      _progress = 1.0;
      return;
    }

    int loaded = 0;
    void inc() {
      loaded++;
      setState(() {
        _progress = loaded / totalCount;
      });
    }

    for (final path in images) {
      await Flame.images.load(path);
      inc();
    }

    for (final path in audios) {
      await FlameAudio.audioCache.load(path);
      inc();
    }

    FlameAudio.bgm.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<void>(
        future: _loadingFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done &&
              !_didNavigate) {
            _didNavigate = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => GamePage(mapCode: widget.mapCode),
                ),
              );
            });
          }

          return _buildLoadingUI(context);
        },
      ),
    );
  }

  Widget _buildLoadingUI(BuildContext context) {
    // 규칙 텍스트 등은 생략, 이전 답변 코드 재활용해도 됨
    print('[GameLoadingBuilder] LoadingUI를 build중입니다.');

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LinearProgressIndicator(
            value: (_progress <= 0 || _progress.isNaN) ? null : _progress,
          ),
          const SizedBox(height: 16),
          Text(
            _progress <= 0
                ? '로딩 준비 중...'
                : '${(_progress * 100).toStringAsFixed(0)} %',
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}