import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GameScoreDisplay extends StatelessWidget {
  const GameScoreDisplay({
    super.key,
    required this.scoreListenable,
  });

  final ValueListenable<int> scoreListenable;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: scoreListenable,
      builder: (context, score, _) {
        final scoreText = score.toString().padLeft(6, '0'); // 000123 형식

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.white24, width: 1),
          ),
          child: Text(
            'SCORE $scoreText',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        );
      },
    );
  }
}
