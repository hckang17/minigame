import 'package:flutter/material.dart';
import 'package:mygame/view/page/gamepage.dart';

import '../view/page/landing_page.dart';
import '../view/page/main_page.dart';
import '../view/page/setting_page.dart';

class AppRoutes {
  static const landing = '/';
  static const main = '/main';
  static const setting = '/setting';
  static const game = '/game';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.landing:
        return MaterialPageRoute(
          builder: (_) => const LandingPage(),
          settings: settings,
        );
      case AppRoutes.main:
        return MaterialPageRoute(
          builder: (_) => const MainPage(),
          settings: settings,
        );
      case AppRoutes.setting:
        return MaterialPageRoute(
          builder: (_) => const SettingPage(),
          settings: settings,
        );
      case AppRoutes.game:
        return MaterialPageRoute(
          builder: (_) => const GamePage(),
          settings: settings,
        );
      default:
        // 알 수 없는 라우트 들어오면 일단 메인으로
        return MaterialPageRoute(
          builder: (_) => const MainPage(),
          settings: settings,
        );
    }
  }
}