import 'package:flutter/material.dart';

import 'router/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter 2D Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      initialRoute: AppRoutes.landing,           // ✅ 시작 페이지
      onGenerateRoute: AppRouter.onGenerateRoute, // ✅ 라우터 분리
    );
  }
}