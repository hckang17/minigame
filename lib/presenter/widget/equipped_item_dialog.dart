import 'package:flutter/material.dart';
import 'package:mygame/model/ability/item_ability.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/presenter/widget/item_artwork.dart';

enum EquippedItemDialogAction { unequip, change }

/// 장착 아이템의 상세 정보와 후속 작업을 제공하는 재사용 가능한 Dialog.
class EquippedItemDialog extends StatelessWidget {
  const EquippedItemDialog({
    required this.ownedItem,
    required this.item,
    super.key,
  });

  final OwnedItem ownedItem;
  final GameItem item;

  static Future<EquippedItemDialogAction?> show(
    BuildContext context, {
    required OwnedItem ownedItem,
    required GameItem item,
  }) {
    return showDialog<EquippedItemDialogAction>(
      context: context,
      barrierColor: const Color(0xcc020910),
      builder: (_) => EquippedItemDialog(ownedItem: ownedItem, item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rarityColor = itemRarityColor(item.rarity);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 680),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xff0c2233),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: rarityColor.withValues(alpha: .85),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: rarityColor.withValues(alpha: .22),
                blurRadius: 30,
              ),
              const BoxShadow(color: Colors.black54, blurRadius: 24),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        rarityColor.withValues(alpha: .28),
                        const Color(0xff102c42),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      ItemArtwork(item: item, size: 76),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${item.rarity.label} · ${_usageStatus(ownedItem)}',
                              style: TextStyle(
                                color: rarityColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: '닫기',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (item.description.isNotEmpty) ...[
                          Text(
                            item.description,
                            style: const TextStyle(
                              color: Color(0xffb5c8d7),
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        const Divider(color: Color(0xff38566d)),
                        const SizedBox(height: 8),
                        const Text(
                          '아이템 능력치',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _AbilityTile(
                          label: '주능력',
                          ability: item.mainAbility,
                          accent: rarityColor,
                        ),
                        for (final ability in item.secondaryAbilities)
                          _AbilityTile(
                            label: '보조능력',
                            ability: ability,
                            accent: const Color(0xff62c9ff),
                          ),
                        const SizedBox(height: 8),
                        const Divider(color: Color(0xff38566d)),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        key: const ValueKey('equipped_item_unequip_button'),
                        onPressed: () => Navigator.of(context)
                            .pop(EquippedItemDialogAction.unequip),
                        icon: const Icon(Icons.link_off_rounded),
                        label: const Text('해제하기'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xffff8d8d),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        key: const ValueKey('equipped_item_change_button'),
                        onPressed: () => Navigator.of(context)
                            .pop(EquippedItemDialogAction.change),
                        icon: const Icon(Icons.swap_horiz_rounded),
                        label: const Text('변경하기'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('닫기'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AbilityTile extends StatelessWidget {
  const _AbilityTile({
    required this.label,
    required this.ability,
    required this.accent,
  });

  final String label;
  final ItemAbility ability;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xff132f46),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: .35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ability.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  ability.description,
                  style: const TextStyle(
                    color: Color(0xffb8c9d6),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                if (!ability.isPassive) ...[
                  const SizedBox(height: 6),
                  const Text(
                    '조건부 발동',
                    style: TextStyle(
                      color: Color(0xffffc45c),
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _usageStatus(OwnedItem owned) {
  switch (owned.usageType) {
    case ItemUsageType.unlimited:
      return '무제한';
    case ItemUsageType.timeLimited:
      final expiresAt = owned.expiresAt;
      if (expiresAt == null) return '기간 정보 없음';
      final remaining = expiresAt.difference(DateTime.now()).inDays;
      return remaining < 0 ? '기간 만료' : '$remaining일 남음';
    case ItemUsageType.countLimited:
      return '${owned.usesRemaining ?? 0}회 남음';
  }
}
