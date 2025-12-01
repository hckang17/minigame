import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mygame/model/character_ability.dart';
import 'package:mygame/provider/userDataProvider.dart';

class GameOverOverlay extends ConsumerStatefulWidget {
  const GameOverOverlay({
    super.key,
    required this.elapsedTime,
    required this.score,
    required this.playerAbility,
    required this.onPressedHome,
  });

  final Duration elapsedTime;
  final int score;
  final PlayerAbility playerAbility;
  final VoidCallback onPressedHome;

  @override
  ConsumerState<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends ConsumerState<GameOverOverlay> {
  bool _rewardGiven = false;

  int _rewardGold = 0;
  int _rewardExp = 0;

  /// 능력치 때문에 추가로 더/덜 받은 양
  int _bonusGold = 0;
  int _bonusExp = 0;

  String _formatDuration(Duration d) {
    final totalMs = d.inMilliseconds;
    final minutes = (totalMs ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((totalMs % 60000) ~/ 1000).toString().padLeft(2, '0');
    final millis = (totalMs % 1000).toString().padLeft(3, '0');
    return '$minutes:$seconds:$millis';
  }

  // ───────── 기본 보상 공식 ─────────
  int _calculateBaseGold(Duration elapsed) {
    final seconds = elapsed.inSeconds;
    return seconds * 100; // 1초당 100골드
  }

  int _calculateBaseExp(Duration elapsed) {
    final seconds = elapsed.inSeconds;
    return seconds * 10; // 1초당 10exp
  }

  // ───────── 능력치 보정 적용 ─────────
  // 최종골드 = ( (기본골드 + goldBonus) * (1 + goldBonusRate) ).toInt()
  int _applyGoldBonus(int baseGold, PlayerAbility ability) {
    final withFlat = baseGold + ability.goldBonus;
    final withRate = withFlat * (1.0 + ability.goldBonusRate);
    final result = withRate.toInt();
    return result < 0 ? 0 : result; // 음수 방지
  }

  // 최종EXP = ( (기본EXP + expBonus) * (1 + expBonusRate) ).toInt()
  int _applyExpBonus(int baseExp, PlayerAbility ability) {
    final withFlat = baseExp + ability.expBonus;
    final withRate = withFlat * (1.0 + ability.expBonusRate);
    final result = withRate.toInt();
    return result < 0 ? 0 : result;
  }

  @override
  void initState() {
    super.initState();

    // 위젯 첫 마운트 시 보상 1회 지급
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_rewardGiven) return;

      final baseGold = _calculateBaseGold(widget.elapsedTime);
      final baseExp = _calculateBaseExp(widget.elapsedTime);

      final ability = widget.playerAbility;

      final rewardGold = _applyGoldBonus(baseGold, ability);
      final rewardExp = _applyExpBonus(baseExp, ability);

      _rewardGold = rewardGold;
      _rewardExp = rewardExp;

      _bonusGold = rewardGold - baseGold;
      _bonusExp = rewardExp - baseExp;

      final userNotifier = ref.read(userDataProvider.notifier);
      userNotifier.addGold(rewardGold);
      userNotifier.addExp(rewardExp);

      _rewardGiven = true;

      print(
        '[GameOverOverlay] 보상 지급 → '
        'BaseGold: $baseGold, FinalGold: $rewardGold (bonus: $_bonusGold), '
        'BaseExp: $baseExp, FinalExp: $rewardExp (bonus: $_bonusExp)',
      );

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

            // 🔥 보상 표시 UI: GOLD +최종값 (+보너스), EXP +최종값 (+보너스)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _RewardText(
                  label: 'GOLD',
                  value: _rewardGold,
                  bonus: _bonusGold,
                  color: Colors.amber[800] ?? Colors.amber,
                ),
                _RewardText(
                  label: 'EXP',
                  value: _rewardExp,
                  bonus: _bonusExp,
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
    this.bonus = 0,
  });

  final String label;
  final int value;
  final int bonus;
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
        if (bonus != 0) ...[
          SizedBox(width: 4.w),
          Text(
            bonus > 0 ? '(+${bonus})' : '(${bonus})',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: bonus > 0 ? Colors.green : Colors.redAccent,
            ),
          ),
        ],
      ],
    );
  }
}