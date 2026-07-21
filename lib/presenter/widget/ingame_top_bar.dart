import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/provider/user_data_provider.dart';

class GameTopBar extends ConsumerWidget {
  const GameTopBar({
    super.key,
    required this.mapName,
    required this.onPressedPause,
    this.isPaused = false,
  });

  final String mapName;
  final VoidCallback onPressedPause;
  final bool isPaused;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userDataProvider);

    return Container(
      height: 70.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      color: Colors.white.withValues(alpha: 1),
      child: Row(
        children: [
          /// ─ Left Zone : Nickname / Gold / Diamonds
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1줄: 아이콘 + Nickname
                Row(
                  children: [
                    Icon(
                      Icons.person,
                      size: 15.sp,
                      color: Colors.black,
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        user.nickname,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 4.h),

                // 2줄: Gold + Diamonds
                Row(
                  children: [
                    _CurrencyChip(
                      icon: Icons.monetization_on,
                      label: '${user.gold}',
                    ),
                    SizedBox(width: 6.w),
                    _CurrencyChip(
                      icon: Icons.diamond,
                      label: '${user.diamonds}',
                    ),
                  ],
                ),
              ],
            ),
          ),

          /// ─ Center Zone : Map Name
          Expanded(
            child: Center(
              child: Text(
                mapName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          /// ─ Right Zone : Pause Button
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                height: 40.h,
                child: OutlinedButton(
                  onPressed: onPressedPause,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.black),
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    isPaused ? 'Resume' : 'Pause',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 6.w,
        vertical: 3.h,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: Colors.black26,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14.sp,
            color: Colors.amber,
          ),
          SizedBox(width: 3.w),
          Text(
            label,
            style: TextStyle(
              color: Colors.black,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
