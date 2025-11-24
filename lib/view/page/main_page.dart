import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/provider/settingDataProvider.dart';
import '../../router/app_router.dart';
import 'package:mygame/main.dart';

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> with RouteAware {
  @override
  void initState() {
    super.initState();

    // 1. 첫 진입 시 현재 설정 볼륨으로 대기실 BGM 재생
    final setting = ref.read(settingProvider);

    FlameAudio.bgm.stop();
    FlameAudio.bgm.play(
      'bgm/waitroom.mp3',
      volume: setting.volume,
    );

    // 2. 설정값 변경 감지해서 BGM 볼륨 반영
    //    (슬라이더로 volume 바꿀 때마다 호출됨)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listen(settingProvider, (previous, next) {
        if (previous == null || previous.volume != next.volume) {
          // 🔁 볼륨 바뀔 때마다 BGM을 새 볼륨으로 재생
          FlameAudio.bgm.stop();
          FlameAudio.bgm.play(
            'bgm/waitroom.mp3',
            volume: next.volume,
          );
        }
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    // MainPage가 완전히 사라질 때 대기실 BGM도 정리할지 여부는 선택사항
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    super.didPopNext();
    // GamePage에서 pop되어 다시 MainPage가 보일 때 호출
    final setting = ref.read(settingProvider);
    FlameAudio.bgm.stop();
    FlameAudio.bgm.play(
      'bgm/waitroom.mp3',
      volume: setting.volume,
    );
  }

  @override
  Widget build(BuildContext context) {
    final setting = ref.watch(settingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Main Menu'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () {
                // TODO :: 캐릭터정보, 설정정보, 유저정보 등 넘겨줘야함.
                // 여기서는 BGM stop은 GamePage에서 해도 되고,
                // 이 버튼에서 해도 됨 (취향)
                FlameAudio.bgm.stop();

                Navigator.of(context).pushNamed(
                  AppRoutes.game,
                  arguments: setting.volume,
                );
              },
              child: const Text('Map1'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamed(AppRoutes.setting);
              },
              child: const Text('설정'),
            ),
          ],
        ),
      ),
    );
  }
}