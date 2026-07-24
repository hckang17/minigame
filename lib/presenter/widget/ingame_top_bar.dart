import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mygame/provider/user_data_provider.dart';

class GameTopBar extends ConsumerWidget {
  const GameTopBar({
    required this.mapName,
    required this.onPressedPause,
    this.isPaused = false,
    super.key,
  });

  final String mapName;
  final VoidCallback onPressedPause;
  final bool isPaused;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userDataProvider);
    final skin = user.equippedPlayerSkin;

    return Container(
      height: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: const BoxDecoration(
        color: Color(0xff081827),
        border: Border(
          bottom: BorderSide(color: Color(0xff244766)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 34.w,
                  height: 34.w,
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xff173b5b),
                    border: Border.all(
                      color: const Color(0xff62b7f1),
                      width: 1.5,
                    ),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/${skin.spritePath}',
                      key: const ValueKey('ingame_user_icon'),
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.none,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.person_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 7.w),
                Expanded(
                  child: Text(
                    user.nickname,
                    key: const ValueKey('ingame_nickname'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                const Expanded(
                  child: Divider(color: Color(0xff52718a), thickness: 1),
                ),
                SizedBox(width: 7.w),
                Flexible(
                  flex: 4,
                  child: Text(
                    mapName,
                    key: const ValueKey('ingame_map_name'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                SizedBox(width: 7.w),
                const Expanded(
                  child: Divider(color: Color(0xff52718a), thickness: 1),
                ),
              ],
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                key: const ValueKey('ingame_pause_button'),
                tooltip: isPaused ? '계속하기' : '일시정지',
                onPressed: onPressedPause,
                icon: Icon(
                  isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                ),
                style: IconButton.styleFrom(
                  minimumSize: Size(38.w, 38.w),
                  backgroundColor: const Color(0xff173b5b),
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xff52718a)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11.r),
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
