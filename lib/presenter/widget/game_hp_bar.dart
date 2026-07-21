import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GameHpBar extends StatefulWidget {
  const GameHpBar({
    super.key,
    required this.hpRatioListenable,
    required this.currentHpListenable,
    required this.maxHpListenable,
  });

  final ValueListenable<double> hpRatioListenable;
  final ValueListenable<int> currentHpListenable;
  final ValueListenable<int> maxHpListenable;

  @override
  State<GameHpBar> createState() => _GameHpBarState();
}

class _GameHpBarState extends State<GameHpBar> {
  double _lastRatio = 1.0;
  bool _flash = false;

  @override
  void initState() {
    super.initState();

    widget.hpRatioListenable.addListener(_handleHpChange);
  }

  @override
  void dispose() {
    widget.hpRatioListenable.removeListener(_handleHpChange);
    super.dispose();
  }

  void _handleHpChange() {
    double newRatio = widget.hpRatioListenable.value;

    // ↓ HP 감소했을 때만 Flash!
    if (newRatio < _lastRatio) {
      _triggerFlash();
    }

    _lastRatio = newRatio;
  }

  void _triggerFlash() {
    setState(() => _flash = true);

    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) setState(() => _flash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: widget.hpRatioListenable,
      builder: (context, hpRatio, _) {
        final clampedRatio = hpRatio.clamp(0.0, 1.0);

        return Container(
          alignment: Alignment.bottomCenter,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            width: 1.sw,
            height: 40.h,
            color: _flash
                ? Colors.red.withValues(alpha: 0.4) // 🔥 Flash 색상
                : Colors.black.withValues(alpha: 0.9), // 기본 배경

            padding: EdgeInsets.symmetric(
              horizontal: 8.w,
              vertical: 10.h,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // ① 빈 HP 배경
                Container(
                  width: double.infinity,
                  height: 40.h,
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.25),
                  ),
                ),

                // ② 실제 HP Bar
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: clampedRatio,
                      child: Container(
                        height: 40.h,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ),
                ),

                // ③ 중앙 HP 텍스트
                Text(
                  "${widget.currentHpListenable.value} / ${widget.maxHpListenable.value}",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 10.sp,
                    shadows: const [
                      Shadow(
                        color: Colors.black,
                        blurRadius: 3,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
