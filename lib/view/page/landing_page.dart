import 'package:flutter/material.dart';
import '../../router/app_router.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          child: const Text('TAP TO START'),
          onPressed: () {
            // 메인 페이지로 넘어가기 (뒤로가기 못 하게 하고 싶으면 pushReplacementNamed)
            Navigator.of(context).pushReplacementNamed(AppRoutes.main);
          },
        ),
      ),
    );
  }
}