import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/provider/userDataProvider.dart';

class GameOverOverlay extends ConsumerStatefulWidget {
  const GameOverOverlay({
    super.key,
    required this.elapsedTime,
    required this.score,
    required this.onPressedHome,
  });

  final Duration elapsedTime;
  final int score;
  final VoidCallback onPressedHome;

  @override
  ConsumerState<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends ConsumerState<GameOverOverlay> {
  bool _rewardGiven = false;

  int _rewardGold = 0;
  int _rewardExp = 0;

  String _formatDuration(Duration d) {
    final totalMs = d.inMilliseconds;
    final minutes = (totalMs ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((totalMs % 60000) ~/ 1000).toString().padLeft(2, '0');
    final millis = (totalMs % 1000).toString().padLeft(3, '0');
    return '$minutes:$seconds:$millis';
  }

  // TODO :: 게임보상 공식 정하기
  int _calculateGoldReward(Duration elapsed) {
    final seconds = elapsed.inSeconds;
    return seconds * 100; // 1초당 100골드
  }

  int _calculateExpReward(Duration elapsed) {
    final seconds = elapsed.inSeconds;
    return seconds * 10; // 1초당 10exp
  }

  @override
  void initState() {
    super.initState();

    // 위젯 첫 마운트 시 보상 1회 지급
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_rewardGiven) return;

      final rewardGold =
          _calculateGoldReward(widget.elapsedTime);
      final rewardExp =
          _calculateExpReward(widget.elapsedTime);

      _rewardGold = rewardGold;
      _rewardExp = rewardExp;

      final userNotifier = ref.read(userDataProvider.notifier);
      userNotifier.addGold(rewardGold);
      userNotifier.addExp(rewardExp);

      _rewardGiven = true;

      print('[GameOverOverlay] 보상 지급 - Gold: $rewardGold, Exp: $rewardExp');

      // 보상 수치가 화면에 바로 반영되도록 setState
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final timeText = _formatDuration(widget.elapsedTime);
    final scoreText = widget.score.toString().padLeft(6, '0');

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

            // 플레이 시간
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

            // 점수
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

            SizedBox(height: 16.h),

            // 🔥 보상 표시 UI: GOLD + %d      EXP + %d
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _RewardText(
                  label: 'GOLD',
                  value: _rewardGold,
                  color: Colors.amber[800] ?? Colors.amber,
                ),
                _RewardText(
                  label: 'EXP',
                  value: _rewardExp,
                  color: Colors.blueAccent,
                ),
              ],
            ),

            SizedBox(height: 24.h),

            SizedBox(
              width: double.infinity,
              height: 44.h,
              child: ElevatedButton(
                onPressed: widget.onPressedHome,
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

class _RewardText extends StatelessWidget {
  const _RewardText({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label ',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey[800],
          ),
        ),
        Text(
          '+$value',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
