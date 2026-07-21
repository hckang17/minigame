import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/text.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 🔥 데미지 숫자 텍스트 (Stroke + 그림자 + 위로 떠오름)
class DamageText extends Component with HasGameRef {
  double _life;
  final double riseSpeed;

  final Vector2 startPosition;
  final String text;

  DamageText({
    required Vector2 position,
    required this.text,
    double life = 0.8,
    this.riseSpeed = 30.0,
  })  : _life = life,
        startPosition = position.clone();

  late TextComponent _strokeText;
  late TextComponent _mainText;

  @override
  Future<void> onLoad() async {
    // 🔲 Stroke (white outline)
    _strokeText = TextComponent(
      text: text,
      anchor: Anchor.center,
      position: startPosition.clone(),
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: ui.FontWeight.w900,
          foreground: ui.Paint()
            ..style = ui.PaintingStyle.stroke
            ..strokeWidth = 2.sp
            ..color = const ui.Color(0xFFFFFFFF),
        ),
      ),
    );

    // 🔴 Main text (red + glow)
    _mainText = TextComponent(
      text: text,
      anchor: Anchor.center,
      position: startPosition.clone(),
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: ui.FontWeight.w800,
          color: const ui.Color.fromARGB(255, 255, 40, 40),
          shadows: const [
            ui.Shadow(
              offset: ui.Offset(0, 0),
              blurRadius: 6,
              color: ui.Color.fromARGB(180, 255, 255, 255),
            ),
          ],
        ),
      ),
    );

    add(_strokeText);
    add(_mainText);
  }

  @override
  void update(double dt) {
    super.update(dt);

    _life -= dt;

    // 상승만 적용
    _strokeText.position.y -= riseSpeed * dt;
    _mainText.position.y -= riseSpeed * dt;

    // 수명 끝나면 제거
    if (_life <= 0) {
      removeFromParent();
    }
  }
}

/// 🔥 Score 숫자 텍스트 (Stroke + 그림자 + 위로 떠오름)
class ScorePlusText extends Component with HasGameRef {
  double _life;
  final double riseSpeed;

  final Vector2 startPosition;
  final String text;

  ScorePlusText({
    required Vector2 position,
    required this.text,
    double life = 0.8,
    this.riseSpeed = 30.0,
  })  : _life = life,
        startPosition = position.clone();

  late TextComponent _strokeText;
  late TextComponent _mainText;

  @override
  Future<void> onLoad() async {
    // 🔲 Stroke (white outline)
    _strokeText = TextComponent(
      text: text,
      anchor: Anchor.center,
      position: startPosition.clone(),
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: ui.FontWeight.w900,
          foreground: ui.Paint()
            ..style = ui.PaintingStyle.stroke
            ..strokeWidth = 1.sp
            ..color = const ui.Color(0xFFFFFFFF),
        ),
      ),
    );

    // 🔴 Main text (red + glow)
    _mainText = TextComponent(
      text: text,
      anchor: Anchor.center,
      position: startPosition.clone(),
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: ui.FontWeight.w800,
          color: const ui.Color.fromARGB(255, 0, 110, 255),
          shadows: const [
            ui.Shadow(
              offset: ui.Offset(0, 0),
              blurRadius: 6,
              color: ui.Color.fromARGB(180, 255, 255, 255),
            ),
          ],
        ),
      ),
    );

    add(_strokeText);
    add(_mainText);
  }

  @override
  void update(double dt) {
    super.update(dt);

    _life -= dt;

    // 상승만 적용
    _strokeText.position.y -= riseSpeed * dt;
    _mainText.position.y -= riseSpeed * dt;

    // 수명 끝나면 제거
    if (_life <= 0) {
      removeFromParent();
    }
  }
}

/// 🔥 Score 숫자 텍스트 (Stroke + 그림자 + 위로 떠오름)
class HPPlusText extends Component with HasGameRef {
  double _life;
  final double riseSpeed;

  final Vector2 startPosition;
  final String text;

  HPPlusText({
    required Vector2 position,
    required this.text,
    double life = 0.8,
    this.riseSpeed = 30.0,
  })  : _life = life,
        startPosition = position.clone();

  late TextComponent _strokeText;
  late TextComponent _mainText;

  @override
  Future<void> onLoad() async {
    // 🔲 Stroke (white outline)
    _strokeText = TextComponent(
      text: text,
      anchor: Anchor.center,
      position: startPosition.clone(),
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: ui.FontWeight.w900,
          foreground: ui.Paint()
            ..style = ui.PaintingStyle.stroke
            ..strokeWidth = 1.sp
            ..color = const ui.Color(0xFFFFFFFF),
        ),
      ),
    );

    // 🔴 Main text (red + glow)
    _mainText = TextComponent(
      text: text,
      anchor: Anchor.center,
      position: startPosition.clone(),
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: ui.FontWeight.w800,
          color: const ui.Color.fromARGB(255, 13, 255, 0),
          shadows: const [
            ui.Shadow(
              offset: ui.Offset(0, 0),
              blurRadius: 6,
              color: ui.Color.fromARGB(180, 255, 255, 255),
            ),
          ],
        ),
      ),
    );

    add(_strokeText);
    add(_mainText);
  }

  @override
  void update(double dt) {
    super.update(dt);

    _life -= dt;

    // 상승만 적용
    _strokeText.position.y -= riseSpeed * dt;
    _mainText.position.y -= riseSpeed * dt;

    // 수명 끝나면 제거
    if (_life <= 0) {
      removeFromParent();
    }
  }
}
