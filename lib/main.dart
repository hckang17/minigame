import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mygame/services/hive_service.dart';
import 'package:mygame/services/catalog_service.dart';

import 'router/app_router.dart';

/// 🔔 전역 RouteObserver 선언 (MainPage에서 import해서 사용)
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await CatalogService.initialize();
  await HiveService.initHive(); // 🔥 여기서 박스 연 다음

  // Android 오디오 포커스 무시하도록 설정
  AudioPlayer.global.setAudioContext(
    AudioContext(
      android: const AudioContextAndroid(
        contentType: AndroidContentType.music,
        usageType: AndroidUsageType.game,
        audioFocus: AndroidAudioFocus.none, // 🔥 핵심
        isSpeakerphoneOn: false,
        stayAwake: false,
      ),
    ),
  );
  // 🔊 BGM 시스템 초기화
  FlameAudio.bgm.initialize();

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 👉 여기서 ScreenUtilInit으로 전체 앱을 감쌈
    return ScreenUtilInit(
      // 네가 기준으로 잡고 싶은 디자인 사이즈
      designSize: const Size(400, 900),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Flutter 2D Game',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          initialRoute: AppRoutes.landing,
          onGenerateRoute: AppRouter.onGenerateRoute,
          navigatorObservers: [routeObserver],
        );
      },
    );
  }
}
