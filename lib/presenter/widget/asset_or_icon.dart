import 'package:flutter/material.dart';

/// 에셋이 준비되기 전에도 같은 레이아웃을 유지하기 위한 공용 아이콘입니다.
class AssetOrIcon extends StatelessWidget {
  const AssetOrIcon({
    super.key,
    required this.fallbackIcon,
    this.assetPath,
    this.size = 32,
    this.color,
    this.fit = BoxFit.contain,
  });

  final String? assetPath;
  final IconData fallbackIcon;
  final double size;
  final Color? color;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (assetPath == null || assetPath!.isEmpty) {
      return Icon(fallbackIcon, size: size, color: color);
    }

    return Image.asset(
      assetPath!,
      width: size,
      height: size,
      fit: fit,
      errorBuilder: (_, __, ___) =>
          Icon(fallbackIcon, size: size, color: color),
    );
  }
}
