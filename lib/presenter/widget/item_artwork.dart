import 'package:flutter/material.dart';
import 'package:mygame/model/item.dart';

/// 아이템 등급 프레임과 투명 아이콘을 겹쳐 그리는 공용 위젯.
class ItemArtwork extends StatelessWidget {
  const ItemArtwork({
    required this.item,
    required this.size,
    this.fallbackColor,
    super.key,
  });

  final GameItem item;
  final double size;
  final Color? fallbackColor;

  @override
  Widget build(BuildContext context) {
    final color = fallbackColor ?? itemRarityColor(item.rarity);
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final decodeSize = (size * pixelRatio).round();

    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            item.rarity.frameAssetPath,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            cacheWidth: decodeSize,
            cacheHeight: decodeSize,
            errorBuilder: (_, __, ___) => DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: .24),
                border: Border.all(color: color, width: 2),
                borderRadius: BorderRadius.circular(size * .16),
              ),
            ),
          ),
          Positioned(
            left: size * .12,
            top: size * .14,
            right: size * .10,
            bottom: size * .08,
            child: Image.asset(
              item.iconAssetPath,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              cacheWidth: (decodeSize * .78).round(),
              cacheHeight: (decodeSize * .78).round(),
              errorBuilder: (_, __, ___) => Icon(
                itemFallbackIcon(item.iconKey),
                size: size * .62,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

IconData itemFallbackIcon(String key) => switch (key) {
      'badge' => Icons.auto_awesome_rounded,
      'charm' => Icons.brightness_7_rounded,
      'shield' => Icons.shield_rounded,
      'boots' => Icons.directions_run_rounded,
      'medal' => Icons.military_tech_rounded,
      'kit' => Icons.medical_services_rounded,
      'coin' => Icons.monetization_on_rounded,
      _ => Icons.inventory_2_rounded,
    };

Color itemRarityColor(ItemRarity rarity) => switch (rarity) {
      ItemRarity.normal => const Color(0xff9db1c0),
      ItemRarity.rare => const Color(0xff58b9ff),
      ItemRarity.epic => const Color(0xffc978ff),
      ItemRarity.unique => const Color(0xffffb34e),
      ItemRarity.legendary => const Color(0xff35d780),
    };
