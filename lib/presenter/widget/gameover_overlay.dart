import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/item_effect_activation.dart';
import 'package:mygame/presenter/widget/item_effect_notice.dart';
import 'package:mygame/provider/user_data_provider.dart';
import 'package:mygame/services/calculate_reward.dart';

class GameOverOverlay extends ConsumerStatefulWidget {
  const GameOverOverlay({
    super.key,
    required this.elapsedTime,
    required this.score,
    required this.playerAbility,
    required this.itemEffectActivations,
    required this.onPressedHome,
  });

  final Duration elapsedTime;
  final int score;
  final AbilityStats playerAbility;
  final List<ItemEffectActivation> itemEffectActivations;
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

  @override
  void initState() {
    super.initState();

    // 위젯 첫 마운트 시 보상 1회 지급
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_rewardGiven) return;

      final reward = RewardCalculator.calculate(
        elapsedTime: widget.elapsedTime,
        ability: widget.playerAbility,
      );

      _rewardGold = reward.gold;
      _rewardExp = reward.exp;

      _bonusGold = reward.bonusGold;
      _bonusExp = reward.bonusExp;

      final userNotifier = ref.read(userDataProvider.notifier);
      userNotifier.addGold(reward.gold);
      userNotifier.addExp(reward.exp);

      _rewardGiven = true;

      debugPrint(
        '[GameOverOverlay] 보상 지급 → '
        'BaseGold: ${reward.baseGold}, FinalGold: ${reward.gold} '
        '(bonus: $_bonusGold), BaseExp: ${reward.baseExp}, '
        'FinalExp: ${reward.exp} (bonus: $_bonusExp)',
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
      color: Colors.black.withValues(alpha: 0.7),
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
            if (widget.itemEffectActivations.isNotEmpty) ...[
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: .24.sh),
                child: SingleChildScrollView(
                  child: ItemEffectNoticeStack(
                    activations: widget.itemEffectActivations,
                  ),
                ),
              ),
              SizedBox(height: 14.h),
            ],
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
            bonus > 0 ? '(+$bonus)' : '($bonus)',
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
