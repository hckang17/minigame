import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/provider/user_data_provider.dart';
import 'package:mygame/router/app_router.dart';

class MainTopBar extends ConsumerWidget {
  const MainTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userDataProvider);
    final level = user.exp ~/ 1000 + 1;
    final levelProgress = (user.exp % 1000) / 1000;
    final skin = user.equippedPlayerSkin;

    return Container(
      height: 86,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xff081827),
        border: Border(bottom: BorderSide(color: Color(0xff244766))),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xff173b5b),
              border: Border.all(color: const Color(0xff62b7f1), width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/${skin.spritePath}',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(Icons.person),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            flex: 5,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.nickname,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final progress = ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        minHeight: 7,
                        value: levelProgress,
                        color: const Color(0xff22a7f0),
                        backgroundColor: const Color(0xff253849),
                      ),
                    );
                    if (constraints.maxWidth < 70) {
                      return Tooltip(message: 'Lv. $level', child: progress);
                    }
                    return Row(
                      children: [
                        Text(
                          'Lv. $level',
                          style: const TextStyle(
                            color: Color(0xffffd45c),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(child: progress),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _CurrencyChip(
            key: const ValueKey('main_gold_currency'),
            assetPath: 'assets/images/currency/gold_coin.png',
            fallbackIcon: Icons.monetization_on_rounded,
            value: user.gold,
          ),
          const SizedBox(width: 6),
          _CurrencyChip(
            key: const ValueKey('main_diamond_currency'),
            assetPath: 'assets/images/currency/diamond_single.png',
            fallbackIcon: Icons.diamond_rounded,
            value: user.diamonds,
          ),
          const SizedBox(width: 6),
          IconButton.filledTonal(
            tooltip: '환경설정',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.setting),
            icon: const Icon(Icons.settings_rounded),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xff1b2f42),
              foregroundColor: Colors.white,
              side: const BorderSide(color: Color(0xff587087)),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({
    required this.assetPath,
    required this.fallbackIcon,
    required this.value,
    super.key,
  });

  final String assetPath;
  final IconData fallbackIcon;
  final int value;

  String get formattedValue {
    final digits = value.toString();
    return digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 66),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xff102538),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xff38536b)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            assetPath,
            key: ValueKey(assetPath),
            width: 24,
            height: 24,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, __, ___) => Icon(
              fallbackIcon,
              size: 22,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              formattedValue,
              overflow: TextOverflow.fade,
              maxLines: 1,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
