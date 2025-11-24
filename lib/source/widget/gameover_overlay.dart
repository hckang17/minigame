import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:ui' as ui;

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({
    super.key,
    required this.elapsedTime,
    required this.score,
    required this.onPressedHome,
  });

  final Duration elapsedTime;
  final int score;
  final VoidCallback onPressedHome;

  String _formatDuration(Duration d) {
    final totalMs = d.inMilliseconds;
    final minutes = (totalMs ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((totalMs % 60000) ~/ 1000).toString().padLeft(2, '0');
    final millis = (totalMs % 1000).toString().padLeft(3, '0');
    return '$minutes:$seconds:$millis';
  }

  @override
  Widget build(BuildContext context) {
    final timeText = _formatDuration(elapsedTime);
    final scoreText = score.toString().padLeft(6, '0');

    return Container(
      width: 1.sw,
      height: 1.sh,
      color: Colors.black.withOpacity(0.7),
      alignment: Alignment.center,
      child: Container(
        width: 0.8.sw,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'GAME OVER',
              style: TextStyle(
                fontSize: 28.sp,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              '플레이 시간',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey[700],
              ),
            ),
            Text(
              timeText,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                fontFeatures: const [ui.FontFeature.tabularFigures()],
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              '점수',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey[700],
              ),
            ),
            Text(
              scoreText,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                fontFeatures: const [ui.FontFeature.tabularFigures()],
              ),
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              height: 44.h,
              child: ElevatedButton(
                onPressed: onPressedHome,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  '처음으로',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}