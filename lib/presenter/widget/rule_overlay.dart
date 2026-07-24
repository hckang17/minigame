import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RuleOverlay extends StatelessWidget {
  final String text; // 🔥 타이핑된 텍스트
  final Widget? aboveBoard;

  const RuleOverlay({
    super.key,
    required this.text,
    this.aboveBoard,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black54, // 배경 반투명
        child: Align(
          // 🔥 화면 하단에 배치
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: 50.h, // 하단 여백 조절 (필요 시 수정 가능)
              left: 16.w,
              right: 16.w,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (aboveBoard != null) ...[
                  aboveBoard!,
                  SizedBox(height: 10.h),
                ],
                AspectRatio(
                  aspectRatio: 800 / 300,
                  child: Container(
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(
                          'assets/images/ui/information_board.png',
                        ),
                        fit: BoxFit.fill,
                      ),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 16.h,
                    ),
                    child: SingleChildScrollView(
                      child: _buildStrokedText(text),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🔥 외곽선(stroke) + 내부(fill) 텍스트 두 겹 레이어
  Widget _buildStrokedText(String text) {
    final double fontSize = 10.sp;

    return Stack(
      children: [
        // ▷ ① Stroke
        Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            height: 1.4,
            fontWeight: FontWeight.w700,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..color = Colors.white, // 흰색 테두리
          ),
        ),
        // ▷ ② Fill
        Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            height: 1.4,
            fontWeight: FontWeight.w700,
            color: Colors.black87, // 안쪽 글씨 색
          ),
        ),
      ],
    );
  }
}
