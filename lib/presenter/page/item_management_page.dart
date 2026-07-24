import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/model/user_data.dart';
import 'package:mygame/presenter/widget/item_artwork.dart';
import 'package:mygame/provider/user_data_provider.dart';
import 'package:mygame/services/item_effect_engine.dart';

class ItemManagementPage extends ConsumerStatefulWidget {
  const ItemManagementPage({super.key});

  @override
  ConsumerState<ItemManagementPage> createState() => _ItemManagementPageState();
}

class _ItemManagementPageState extends ConsumerState<ItemManagementPage> {
  String? _selectedInstanceId;

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userDataProvider);
    final selectedId = _selectedInstanceId ??
        (user.inventory.isEmpty ? null : user.inventory.first.instanceId);
    final selected = user.inventory
        .where((item) => item.instanceId == selectedId)
        .firstOrNull;

    return Scaffold(
      backgroundColor: const Color(0xff071725),
      appBar: AppBar(
        title: const Text(
          '아이템 정비',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: false,
        backgroundColor: const Color(0xff091a29),
        surfaceTintColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '보유 ${user.inventory.length}',
                style: const TextStyle(
                  color: Color(0xff9fc5df),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff12334d), Color(0xff071725)],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: _EquippedSection(
                        user: user,
                        onSelect: (id) =>
                            setState(() => _selectedInstanceId = id),
                        onUnequip: (index) {
                          ref
                              .read(userDataProvider.notifier)
                              .unequipItemAt(index);
                          _message('아이템을 해제했습니다.');
                        },
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(
                      child: _EffectSummary(user: user),
                    ),
                  ),
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(18, 22, 18, 10),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Icon(Icons.inventory_2_rounded,
                              color: Color(0xffffd45c)),
                          SizedBox(width: 8),
                          Text(
                            '보유 아이템',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 150,
                        mainAxisExtent: 178,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final owned = user.inventory[index];
                          final item = ItemCatalog.of(owned.itemId);
                          final equipped = user.equipments.itemSlots
                              .contains(owned.instanceId);
                          return _InventoryCard(
                            owned: owned,
                            item: item,
                            selected: owned.instanceId == selectedId,
                            equipped: equipped,
                            onTap: () => setState(
                              () => _selectedInstanceId = owned.instanceId,
                            ),
                          );
                        },
                        childCount: user.inventory.length,
                      ),
                    ),
                  ),
                  if (selected != null)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                      sliver: SliverToBoxAdapter(
                        child: _ItemDetail(
                          owned: selected,
                          item: ItemCatalog.of(selected.itemId),
                          equipped: user.equipments.itemSlots
                              .contains(selected.instanceId),
                          onEquip: () {
                            final result = ref
                                .read(userDataProvider.notifier)
                                .equipItem(selected.instanceId);
                            _message(result.message);
                          },
                          onUnequip: () {
                            final index = user.equipments.itemSlots
                                .indexOf(selected.instanceId);
                            ref
                                .read(userDataProvider.notifier)
                                .unequipItemAt(index);
                            _message('아이템을 해제했습니다.');
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EquippedSection extends StatelessWidget {
  const _EquippedSection({
    required this.user,
    required this.onSelect,
    required this.onUnequip,
  });

  final UserData user;
  final ValueChanged<String> onSelect;
  final ValueChanged<int> onUnequip;

  @override
  Widget build(BuildContext context) {
    final inventory = {
      for (final item in user.inventory) item.instanceId: item,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.checkroom_rounded, color: Color(0xffffd45c)),
            SizedBox(width: 8),
            Text(
              '현재 장착 중',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            Spacer(),
            Text(
              '최대 4개',
              style: TextStyle(
                color: Color(0xff9fc5df),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 142,
          child: Row(
            children: List.generate(Equipments.maxItemSlots, (index) {
              final instanceId = user.equipments.itemSlots[index];
              final owned = instanceId == null ? null : inventory[instanceId];
              final item =
                  owned == null ? null : ItemCatalog.maybeOf(owned.itemId);
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == Equipments.maxItemSlots - 1 ? 0 : 8,
                  ),
                  child: _EquippedSlot(
                    slotNumber: index + 1,
                    item: item,
                    onTap:
                        owned == null ? null : () => onSelect(owned.instanceId),
                    onRemove: owned == null ? null : () => onUnequip(index),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _EquippedSlot extends StatelessWidget {
  const _EquippedSlot({
    required this.slotNumber,
    required this.item,
    required this.onTap,
    required this.onRemove,
  });

  final int slotNumber;
  final GameItem? item;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final color =
        item == null ? const Color(0xff456078) : _rarityColor(item!.rarity);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xff0b2031),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 1.5),
          boxShadow: item == null
              ? null
              : [BoxShadow(color: color.withValues(alpha: .2), blurRadius: 10)],
        ),
        child: item == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_rounded,
                      size: 32, color: Color(0xff6f8da5)),
                  const SizedBox(height: 6),
                  Text(
                    '$slotNumber번 슬롯',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xff7892a7),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              )
            : Stack(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ItemArtwork(
                        item: item!,
                        size: 46,
                        fallbackColor: color,
                      ),
                      const SizedBox(height: 7),
                      Text(
                        item!.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item!.rarity.label,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    right: -7,
                    top: -7,
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      iconSize: 18,
                      onPressed: onRemove,
                      icon: const Icon(Icons.cancel_rounded),
                      color: const Color(0xffffd45c),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _EffectSummary extends StatelessWidget {
  const _EffectSummary({required this.user});

  final UserData user;

  @override
  Widget build(BuildContext context) {
    final equipped = user.equippedItems;
    final passive = ItemEffectRuntime(equipped).passiveAbility;
    final lines = _passiveLines(passive);
    final conditionalCount = equipped
        .expand((owned) => ItemCatalog.of(owned.itemId).abilities)
        .where((ability) => !ability.isPassive)
        .length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xff0b2031).withValues(alpha: .94),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xff31536d)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '장착 효과 합계',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          if (lines.isEmpty)
            const Text(
              '장착된 패시브 효과가 없습니다.',
              style: TextStyle(color: Color(0xff89a4b8)),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final line in lines)
                  _StatChip(icon: line.$1, label: line.$2),
              ],
            ),
          if (conditionalCount > 0) ...[
            const SizedBox(height: 10),
            Text(
              '조건부 효과 $conditionalCount개 대기 중',
              style: const TextStyle(
                color: Color(0xff62c9ff),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xff153750),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xffffd45c)),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard({
    required this.owned,
    required this.item,
    required this.selected,
    required this.equipped,
    required this.onTap,
  });

  final OwnedItem owned;
  final GameItem item;
  final bool selected;
  final bool equipped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _rarityColor(item.rarity);
    final usable = owned.isUsableAt(DateTime.now());
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: .23), const Color(0xff091b2a)],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? Colors.white : color,
            width: selected ? 2.5 : 1.3,
          ),
        ),
        child: Opacity(
          opacity: usable ? 1 : .5,
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    item.rarity.label,
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  if (equipped)
                    const Icon(Icons.check_circle_rounded,
                        size: 17, color: Color(0xff63e6a7)),
                ],
              ),
              const Spacer(),
              ItemArtwork(
                item: item,
                size: 58,
                fallbackColor: color,
              ),
              const Spacer(),
              Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 5),
              Text(
                _usageStatus(owned),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xff9eb4c5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemDetail extends StatelessWidget {
  const _ItemDetail({
    required this.owned,
    required this.item,
    required this.equipped,
    required this.onEquip,
    required this.onUnequip,
  });

  final OwnedItem owned;
  final GameItem item;
  final bool equipped;
  final VoidCallback onEquip;
  final VoidCallback onUnequip;

  @override
  Widget build(BuildContext context) {
    final color = _rarityColor(item.rarity);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xff0b2031),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 1.4),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 620;
          final info = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color),
                    ),
                    child: ItemArtwork(
                      item: item,
                      size: 52,
                      fallbackColor: color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${item.rarity.label} · ${_usageStatus(owned)}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                item.description,
                style: const TextStyle(
                  color: Color(0xffb8c8d5),
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              _AbilityLine(title: '주능력', text: item.mainAbility.description),
              for (final ability in item.secondaryAbilities)
                _AbilityLine(title: '보조능력', text: ability.description),
              if (item.exclusiveGroup != null) ...[
                const SizedBox(height: 8),
                const Text(
                  '사용 제약: 같은 계열의 부적과 중복 장착 불가',
                  style: TextStyle(
                    color: Color(0xffffb56b),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          );
          final button = SizedBox(
            width: compact ? double.infinity : 150,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: equipped ? onUnequip : onEquip,
              icon: Icon(equipped ? Icons.close_rounded : Icons.add_rounded),
              label: Text(equipped ? '장착 해제' : '장착'),
              style: ElevatedButton.styleFrom(
                backgroundColor: equipped
                    ? const Color(0xff344b5e)
                    : const Color(0xff176fa6),
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          );
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [info, const SizedBox(height: 14), button],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: info),
              const SizedBox(width: 18),
              button,
            ],
          );
        },
      ),
    );
  }
}

class _AbilityLine extends StatelessWidget {
  const _AbilityLine({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 66,
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xff62c9ff),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

List<(IconData, String)> _passiveLines(AbilityStats ability) {
  return [
    if (ability.maxHp != 0) (Icons.favorite_rounded, '최대 HP +${ability.maxHp}'),
    if (ability.moveSpeed != 0)
      (Icons.directions_run_rounded, '이동 속도 +${ability.moveSpeed.round()}'),
    if (ability.goldBonus != 0)
      (Icons.monetization_on_rounded, '골드 +${ability.goldBonus}'),
    if (ability.goldBonusRate != 0)
      (
        Icons.monetization_on_rounded,
        '골드 +${(ability.goldBonusRate * 100).round()}%'
      ),
    if (ability.expBonus != 0)
      (Icons.auto_awesome_rounded, 'EXP +${ability.expBonus}'),
    if (ability.expBonusRate != 0)
      (
        Icons.auto_awesome_rounded,
        'EXP +${(ability.expBonusRate * 100).round()}%'
      ),
  ];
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

Color _rarityColor(ItemRarity rarity) => switch (rarity) {
      ItemRarity.normal => const Color(0xff9db1c0),
      ItemRarity.rare => const Color(0xff58b9ff),
      ItemRarity.epic => const Color(0xffc978ff),
      ItemRarity.unique => const Color(0xffffb34e),
      ItemRarity.legendary => const Color(0xff35d780),
    };
