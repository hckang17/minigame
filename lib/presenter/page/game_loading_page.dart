import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame/flame.dart';
import 'package:flame_audio/flame_audio.dart';

import 'package:mygame/model/setting.dart';
import 'package:mygame/model/user_data.dart';

import 'package:mygame/provider/setting_data_provider.dart';
import 'package:mygame/provider/user_data_provider.dart';
import 'package:mygame/source/maps/map_common_assets.dart';
import 'package:mygame/source/maps/map_definition.dart';
import 'package:mygame/source/maps/map_register.dart';
import 'package:mygame/presenter/page/game_page.dart';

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

  late final MapDefinition _mapDef; // 🔥 선택된 맵 정의를 보관

  @override
  void initState() {
    super.initState();

    // 1) 맵 정의 먼저 캐싱
    _mapDef = MapRegistry.of(widget.mapCode);

    final setting = ref.read(settingProvider);
    final userData = ref.read(userDataProvider);

    // 2) assets 프리로드 시작
    _loadingFuture = _preloadAssets(
      mapCode: widget.mapCode, // ✅ 여기서 widget.mapCode 사용
      setting: setting,
      userData: userData,
    );
  }

  Future<void> _preloadAssets({
    required String mapCode,
    required Setting setting,
    required UserData userData,
  }) async {
    debugPrint('[GameLoadingPage] - preLoadAssets 게임에 필요한 정보를 가져옵니다...');

    // 1) 맵 정의에서 맵 전용 assets 가져오기
    final mapDef = MapRegistry.of(mapCode);
    final mapAssets = mapDef.assets;

    // 2) GamePage/게임 공통 assets
    const commonAssets = GameCommonAssets.assets;

    // 3) 합치기 (중복 제거)
    final assets = MapAssets.combine([
      mapAssets,
      commonAssets,
    ]);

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
      if (!mounted) return;
      setState(() {
        _progress = loaded / totalCount;
      });
    }

    for (final path in images) {
      debugPrint('[GameLoadingPage] - preloadImage 이미지 path:$path 를 읽어옵니다.');
      await Flame.images.load(path);
      inc();
    }

    for (final path in audios) {
      debugPrint('[GameLoadingPage] - preloadAudio 오디오 path:$path 를 읽어옵니다.');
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
          if (snapshot.hasError) {
            return _buildErrorUI(context, snapshot.error!);
          }

          if (snapshot.connectionState == ConnectionState.done &&
              !_didNavigate) {
            _didNavigate = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  // Future가 완성되면 GamePage로 넘어감.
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
    debugPrint('[GameLoadingBuilder] LoadingUI를 build 중입니다.');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 맵 이름
            Text(
              _mapDef.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // 로딩 바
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
      ),
    );
  }

  Widget _buildErrorUI(BuildContext context, Object error) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  color: Colors.redAccent, size: 48),
              const SizedBox(height: 16),
              const Text(
                '게임 리소스를 불러오지 못했습니다.',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                '$error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('돌아가기'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _progress = 0;
                        _didNavigate = false;
                        _loadingFuture = _preloadAssets(
                          mapCode: widget.mapCode,
                          setting: ref.read(settingProvider),
                          userData: ref.read(userDataProvider),
                        );
                      });
                    },
                    child: const Text('다시 시도'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
