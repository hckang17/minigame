import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GameHpBar extends StatelessWidget {
  const GameHpBar({
    super.key,
    required this.hpRatioListenable,
  });

  final ValueListenable<double> hpRatioListenable;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: hpRatioListenable,
      builder: (context, hpRatio, _) {
        final clampedRatio = hpRatio.clamp(0.0, 1.0);

        return Container(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: 1.sw,
            height: 30.h,
            color: Colors.black.withOpacity(0.9),
            padding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 5.h,
            ),
            child: Stack(
              children: [
                // 배경 (비어있는 HP)
                Container(
                  width: double.infinity,
                  height: 20.h,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),

                // 실제 HP
                FractionallySizedBox(
                  widthFactor: clampedRatio,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    height: 20.h,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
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