import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GameTimerDisplay extends StatelessWidget {
  const GameTimerDisplay({
    super.key,
    required this.timeListenable,
  });

  final ValueListenable<Duration> timeListenable;

  String _formatDuration(Duration d) {
    final totalMs = d.inMilliseconds;
    final minutes = (totalMs ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((totalMs % 60000) ~/ 1000).toString().padLeft(2, '0');
    final millis = (totalMs % 1000).toString().padLeft(3, '0');
    return '$minutes:$seconds:$millis';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Duration>(
      valueListenable: timeListenable,
      builder: (context, time, _) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.white24, width: 1),
          ),
          child: Text(
            _formatDuration(time),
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
