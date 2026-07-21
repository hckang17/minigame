import 'package:flutter/material.dart';
import 'package:mygame/router/app_router.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          child: const Text('TAP TO START'),
          onPressed: () {
            Navigator.of(context).pushReplacementNamed(AppRoutes.main);
          },
        ),
      ),
    );
  }
}
