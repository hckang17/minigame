import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mygame/model/skin.dart';

import 'package:mygame/provider/settingDataProvider.dart';
import 'package:mygame/provider/userDataProvider.dart';
import 'package:mygame/presenter/widget/main_top_bar.dart';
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

    final setting = ref.read(settingProvider);

    FlameAudio.bgm.stop();
    FlameAudio.bgm.play(
      'bgm/waitroom.mp3',
      volume: setting.bgmVolume,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listen(settingProvider, (previous, next) {
        if (previous == null || previous.bgmVolume != next.bgmVolume) {
          FlameAudio.bgm.stop();
          FlameAudio.bgm.play(
            'bgm/waitroom.mp3',
            volume: next.bgmVolume,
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
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    super.didPopNext();
    final setting = ref.read(settingProvider);
    FlameAudio.bgm.stop();
    FlameAudio.bgm.play(
      'bgm/waitroom.mp3',
      volume: setting.bgmVolume,
    );
  }

  @override
  Widget build(BuildContext context) {
    final setting = ref.watch(settingProvider);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: const SafeArea(
          top: true,
          bottom: false,
          child: MainTopBar(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () {
                FlameAudio.bgm.stop();
                // 여기서 map1 code를 넘겨줘야하잖아?
                Navigator.of(context).pushNamed(
                  AppRoutes.game,
                  arguments: "map1",
                );
              },
              child: const Text('Map1'),
            ),
            ElevatedButton(
              onPressed: () {
                FlameAudio.bgm.stop();
                // 여기서 map1 code를 넘겨줘야하잖아?
                Navigator.of(context).pushNamed(
                  AppRoutes.game,
                  arguments: "map2",
                );
              },
              child: const Text('Map2'),
            ),
            const SizedBox(height: 16),

            // -----------------------------
            // 🔥 임시 스킨 변경 버튼
            // -----------------------------
            ElevatedButton(
              onPressed: () {
                ref.read(userDataProvider.notifier)
                    .setPlayerSkin(PlayerSkin.defaultSkin);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('defaultSkin으로 변경!')),
                );
              },
              child: const Text('default_skin'),
            ),
            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: () {
                final testSkin = PlayerSkin.fromId('test_skin');

                ref.read(userDataProvider.notifier)
                    .setPlayerSkin(testSkin);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('test_skin으로 변경!')),
                );
              },
              child: const Text('test_skin'),
            ),
            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: () {
                final testSkin = PlayerSkin.fromId('HPMaxSkin');

                ref.read(userDataProvider.notifier)
                    .setPlayerSkin(testSkin);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('HPMax스킨으로 변경!')),
                );
              },
              child: const Text('HP스킨'),
            ),
          ],
        ),
      ),
    );
  }
}