import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/provider/user_data_provider.dart';
import 'package:mygame/router/app_router.dart';

class MainTopBar extends ConsumerWidget {
  const MainTopBar({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userDataProvider);

    return Container(
      height: 70.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      color: Colors.white.withValues(alpha: 1),
      child: Row(
        children: [
          /// ─ Left Zone : Nickname + Gold + Diamonds + EXP
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nickname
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
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 4.h),

                // Gold + Diamonds + EXP
                Row(
                  children: [
                    _CurrencyChip(
                      icon: Icons.monetization_on,
                      label: '${user.gold}',
                      iconColor: Colors.amber,
                    ),
                    SizedBox(width: 6.w),
                    _CurrencyChip(
                      icon: Icons.diamond,
                      label: '${user.diamonds}',
                      iconColor: Colors.blueAccent,
                    ),
                    SizedBox(width: 6.w),
                    _CurrencyChip(
                      icon: Icons.star,
                      label: '${user.exp}',
                      iconColor: Colors.orangeAccent,
                    ),
                  ],
                ),
              ],
            ),
          ),

          /// ─ Right Zone : Settings (톱니바퀴) 버튼
          SizedBox(
            width: 50.w,
            height: 50.h,
            child: IconButton(
              onPressed: () {
                Navigator.of(context).pushNamed(AppRoutes.setting);
              },
              icon: Icon(
                Icons.settings,
                size: 28.sp,
                color: Colors.black,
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
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color iconColor;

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
            color: iconColor,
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
