import 'package:flutter/material.dart';
import 'package:mygame/presenter/page/game_loading_page.dart';
import 'package:mygame/presenter/page/landing_page.dart';
import 'package:mygame/presenter/page/item_management_page.dart';
import 'package:mygame/presenter/page/main_page.dart';
import 'package:mygame/presenter/page/setting_page.dart';

class AppRoutes {
  static const landing = '/';
  static const main = '/main';
  static const setting = '/setting';
  static const game = '/game';
  static const items = '/items';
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
      case AppRoutes.items:
        return MaterialPageRoute(
          builder: (_) => const ItemManagementPage(),
          settings: settings,
        );
      case AppRoutes.game:
        final String mapCode = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => GameLoadingPage(mapCode: mapCode),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const MainPage(),
          settings: settings,
        );
    }
  }
}
